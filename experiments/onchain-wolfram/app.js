const CONTRACT_ADDRESS = "0x0C40F3f9d74A2eF0Cd7D20DcC2a8772dA84a607d";
const SEPOLIA_RPC = "https://ethereum-sepolia-rpc.publicnode.com";
const SEPOLIA_CHAIN_ID = "0xaa36a7";
const SEPOLIA_NETWORK = { name: "sepolia", chainId: 11155111 };

const ABI = [
    "function mint()",
    "function nextTokenId() view returns (uint256)",
    "function getRule(uint256 tokenId) view returns (uint256)",
    "function generateSVG(uint256 tokenId) view returns (string)",
    "function tokenURI(uint256 tokenId) view returns (string)"
];

const elements = {
    artwork: document.getElementById("artwork"),
    connect: document.getElementById("connect"),
    mint: document.getElementById("mint"),
    token: document.getElementById("token"),
    rule: document.getElementById("rule"),
    status: document.getElementById("status"),
    address: document.getElementById("address"),
    collection: document.getElementById("collection")
};

let readContract;
let walletContract;
let metamaskProvider;

function setStatus(message) {
    elements.status.textContent = message;
}

function errorMessage(error, fallback) {
    return error.shortMessage || error.message || fallback;
}

function initializeReadOnlyProvider() {
    const provider = new ethers.JsonRpcProvider(SEPOLIA_RPC, SEPOLIA_NETWORK);
    readContract = new ethers.Contract(CONTRACT_ADDRESS, ABI, provider);
}

function findMetaMask() {
    return new Promise((resolve) => {
        let provider;

        const handleProvider = (event) => {
            const { info, provider: announcedProvider } = event.detail || {};
            if (info?.rdns === "io.metamask" || info?.name === "MetaMask") {
                provider = announcedProvider;
            }
        };

        window.addEventListener("eip6963:announceProvider", handleProvider);
        window.dispatchEvent(new Event("eip6963:requestProvider"));

        setTimeout(() => {
            window.removeEventListener("eip6963:announceProvider", handleProvider);

            if (provider) {
                resolve(provider);
                return;
            }

            if (window.ethereum?.isMetaMask) {
                resolve(window.ethereum);
                return;
            }

            resolve(window.ethereum?.providers?.find((item) => item.isMetaMask) || null);
        }, 500);
    });
}

async function connectWallet() {
    try {
        setStatus("Finding MetaMask...");
        metamaskProvider = await findMetaMask();

        if (!metamaskProvider) {
            setStatus("MetaMask not found.");
            return;
        }

        const chainId = await metamaskProvider.request({ method: "eth_chainId" });
        if (chainId.toLowerCase() !== SEPOLIA_CHAIN_ID) {
            setStatus("Switching to Sepolia...");
            await metamaskProvider.request({
                method: "wallet_switchEthereumChain",
                params: [{ chainId: SEPOLIA_CHAIN_ID }]
            });
        }

        await metamaskProvider.request({ method: "eth_requestAccounts" });
        const provider = new ethers.BrowserProvider(metamaskProvider);
        const signer = await provider.getSigner();
        const address = await signer.getAddress();

        walletContract = new ethers.Contract(CONTRACT_ADDRESS, ABI, signer);
        elements.address.textContent = address;
        elements.connect.textContent = "CONNECTED";
        elements.mint.disabled = false;
        setStatus("Connected to Sepolia.");
    } catch (error) {
        console.error(error);
        setStatus(errorMessage(error, "Connection failed."));
    }
}

async function showArtwork(tokenId) {
    const [rule, svg] = await Promise.all([
        readContract.getRule(tokenId),
        readContract.generateSVG(tokenId)
    ]);

    elements.token.textContent = tokenId.toString();
    elements.rule.textContent = rule.toString();
    elements.artwork.innerHTML = svg;
    return { rule, svg };
}

async function loadTokenCard(tokenId) {
    const { rule, svg } = await showToken(tokenId);
    const card = document.createElement("article");
    card.className = "token-card";
    card.innerHTML = `
        <div class="token-image">${svg}</div>
        <div class="token-info">
            TOKEN <strong>#${tokenId}</strong><br>
            RULE <strong>${rule}</strong>
        </div>
    `;

    card.addEventListener("click", () => {
        elements.token.textContent = tokenId.toString();
        elements.rule.textContent = rule.toString();
        elements.artwork.innerHTML = svg;
        window.scrollTo({ top: 0, behavior: "smooth" });
    });
    elements.collection.appendChild(card);
}

async function showToken(tokenId) {
    return Promise.all([
        readContract.getRule(tokenId),
        readContract.generateSVG(tokenId)
    ]).then(([rule, svg]) => ({ rule, svg }));
}

async function loadCollection() {
    try {
        setStatus("Loading collection...");
        const nextTokenId = await readContract.nextTokenId();
        elements.collection.replaceChildren();

        if (nextTokenId === 0n) {
            await showArtwork(0n);
            setStatus("No tokens minted yet. Previewing token #0.");
            return;
        }

        await showArtwork(nextTokenId - 1n);
        await Promise.all(
            Array.from({ length: Number(nextTokenId) }, (_, index) => loadTokenCard(BigInt(index)))
        );
        setStatus("Collection loaded.");
    } catch (error) {
        console.error(error);
        setStatus(errorMessage(error, "Could not load collection."));
    }
}

async function mint() {
    if (!walletContract) {
        await connectWallet();
        if (!walletContract) return;
    }

    try {
        elements.mint.disabled = true;
        setStatus("Waiting for MetaMask...");
        const transaction = await walletContract.mint();
        setStatus("Transaction submitted...");
        await transaction.wait();
        setStatus("Minted successfully.");
        await loadCollection();
    } catch (error) {
        console.error(error);
        setStatus(errorMessage(error, "Mint failed."));
    } finally {
        elements.mint.disabled = false;
    }
}

elements.connect.addEventListener("click", connectWallet);
elements.mint.addEventListener("click", mint);

initializeReadOnlyProvider();
loadCollection();
