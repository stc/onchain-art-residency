# Onchain Art Residency
Resources for [Origin Of Primary Source](https://padimai.net/onchain-artist-residency/) Onchain Artist Residency

## Summary
The artistic research throughout the residency period proposes the creation of a living network of generative artworks, inspired by mnemonic devices, mathematical patterns and early computer art. The artworks are stored on-chain, based on a pre-defined set of rules, that are combining blockchain specific metadata, derived from a custom cryptographic hash and the user’s interactions. Within the project, the blockchain is not primarily used to store artworks, but it stores the conditions from which artworks can continually emerge. Rather than defining a single visual or audiovisual output, the initial seed of on-chain instructions describe procedures that remain intentionally open to interpretation, that can be accessed via different forms of media: audiovisual software, mechanical plotter drawings, kinetic installations or performative choreographies and any other medium that can produce new manifestations while preserving the underlying conceptual structure.

## Background

The methodologies of this proposal build upon my previous workshops on generative art, procedural drawing and computational thinking. Based on traditions established by 20th century artists _Sol LeWitt, Yoko Ono, Brian Eno, Vera Molnar, Manfred Mohr_ and the likes, the intended artwork incorporates concepts from the history of instruction-based art, mathematical diagrams and simulations, systems thinking, with a focus on protocol design and the beauty of algorithmic structures. Beyond its aesthetic concerns, the project also draws on the traditions of mail art, net art, and early software art, particularly in its use of alternative modes of distribution that exist outside the conventional gallery ecosystem. By combining blockchain technology with net art and the possibility of redeemable physical artworks distributed by mail, the project explores resilient alternatives to mainstream models of exhibiting and collecting digital art. These experimental approaches prioritize procedures and experiences over fixed objects, allowing the works to exist through repeated execution and reinterpretation across different media and contexts. Much of today’s digital preservation focuses on storing files: images, videos, executable code, or metadata. Yet digital artworks often become inaccessible despite their files remaining available. Websites disappear, dependencies become obsolete, programming languages evolve, and software requires increasingly complex emulation to be experienced. The proposed artwork asks a different question: What if the piece of art that needs preservation is not the artifact, but the method of producing it?  

In contrast to the current instability of NFT marketplaces, this project proposes an alternative approach to the preservation of digital artworks: storing generative algorithms directly on-chain and developing open-source software capable of interpreting these algorithms into visual representations. 

In the case of the proposed work, there is no third party participant involved in the archival process, only the blockchain itself, in the form of a smart contract. The methods for interpreting these pieces are made publicly accessible and reproducible through a set of open-source software components. While the artworks themselves exist on-chain in different forms of pseudocode representing their instruction sets, the processes that transform these instructions into aesthetic experiences can continue to evolve. By using a human readable pseudocode that in its nature closer to poetry than computer code, any future interpreters can perform these instructions, including programming languages, large language models, human or nonhuman performers. Each execution of the artwork becomes another mirror of the original instruction, resulting in structurally faithful transformations, as “the graph” continuously expands as new interpretations reference previous ones.

Another aspect of the artwork is an intended choice of working with the limits and constraints of the blockchain in terms of storage size and the way archived data is associated with memory. As opposed to contemporary mainstream computational culture, where the motivation of production lies in concepts like infinite growth, consumerism and accelerating progress, the situated alternative proposed here is focusing on simplicity, resilience and the practice of long term preservation, using completely transparent, decentralized infrastructures.

## Selection of relevant ruleset examples

- Sol Lewitt’s [Wall Drawing 49](https://www.researchgate.net/figure/Sol-LeWitt-diagram-for-A-Wall-Divided-Vertically-into-Fifteen-Equal-Parts-Each-with-a_fig1_304030943), 1970
![Sol LeWitt's Wall Drawing 70](assets/Lewitt-70.jpg)
According to the principle of his work, LeWitt's wall drawings are usually executed by people other than the artist himself. He would therefore eventually use teams of assistants to create such works. Writing about making wall drawings, LeWitt himself observed in 1971 that _"each person draws a line differently and each person understands words differently"_.


- Luna Maurer, Edo Paulus, Jonathan Puckey, Roel Wouters: [Conditional Design Workbook](https://conditionaldesign.org/workshops/conditional-design-workbook/), 2013
![Conditional Design](assets/conditional-design.jpg)
A design strategy, which is defined by playfully designed sets of rules and conditions that stimulate collaboration between participants and lead to unpredictable outcomes.

- László Moholy-Nagy: EM1 & [EM2](https://www.moma.org/collection/works/78747) and EM3 (Telephone Pictures), 1923
![EM1](assets/moholy-telephone.jpg)
    _“I ordered by telephone from a sign factory five paintings in porcelain enamel,”_ explained Moholy-Nagy, describing how he outsourced the production for this series. _“One of the pictures was delivered in three different sizes, so that I could study the subtle differences in the color relations caused by the enlargement and reduction.”_ (in: MoMA collections)

- Brian Eno & Peter Schmidt: [Oblique Strategies](https://www.kevincann.com/oblique-strategies-brian-eno-peter-schmidt/), 1975
![Oblique Strategies](assets/oblique.jpg)
    A method for problem-solving in creativity, created by the musician Brian Eno and the artist Peter Schmidt and first published in 1975. It consists of a deck of cards, each offering a challenging constraint intended to encourage lateral thinking and break writer's block.

- Yoko Ono: [Instructions](https://monoskop.org/images/archive/6/64/20190320203953!Ono_Yoko_Grapefruit_A_Book_of_Instructions_and_Drawings_2000.pdf), 1964
![Travel Piece](assets/ono-travel.jpg) 
    A series of "event scores" that replace the physical work of art – the traditional stock-in-trade of artists – with instructions that an individual may, or may not, wish to enact.
    
## Subdivision Drawings

The artwork I was working on for the residency is a generative experiment, built from a collection of recursive geometric subdivision structures. In the series, each piece is associated with a unique number, that is derived from the blockchain, at the time of the minting (creation) of the artwork. This seed deterministically controls the layout, colors, and behavior of its animation. The artwork begins with an empty canvas and repeatedly cuts each region into smaller rectangles. Some final pieces move, blink, or respond with sound, turning the static structure into a living drawing.

![SUB-DIV-DRAW-002](assets/sub-div-draw-002.png)
![SUB-DIV-DRAW-001](assets/sub-div-draw-001.png)

As part of the residency, I developed a working prototype of Subdivision Drawings, which can be tried [online here](https://entangled.tools/subdivision-drawings/). This version is implemented on the [Ethereum Sepolia testnet](https://sepolia.etherscan.io/address/0xc591ca2b5ee9B5b0BB2F497816ebD341Bd94C68C), and all the preview SVGs, the live animations with the sounds and the pseudocode are derived directly from the smart contract, there is no external server involved in storing any parts of the project.

As an important concept within the project, the distributed ledger is not primarily used to store the outcome of the artwork, instead it stores the conditions from which different interpretations can continually emerge.

An example pseudocode, saved from the blockchain, that corresponds to token #15:
![Pseudocode](assets/pseudo-code.jpg)

Rather than defining a single visual or audiovisual output, this initial score is stored on-chain as a pseudocode of instructions that describes the procedures needed to realize the artwork. The first part of the instructions try to stay as exact as possible, in order to be able to reconstruct the exact proportions and colors of the initial composition. The closing part involves non-deterministic and unconventional instructions, that can be understood in a more open and unpredictable manner. This way, "Subdivision Drawings" remains open to future interpretations through different media and languages, even when today’s browser implementations become outdated.




## Notes, Readings and Related Art Practice

- Sol Lewitt: [Paragraphs on Conceptual Art](https://mma.pages.tufts.edu/fah188/sol_lewitt/paragraphs%20on%20conceptual%20art.htm)
- Olia Lialina: [Interview in RightClickSave](https://www.rightclicksave.com/article/an-interview-with-olia-lialina)
- Daniel Temkin: [esoteric.codes](https://esoteric.codes/)
- Kei Kreutler: [Artificial Memory](https://summerofprotocols.com/artificial-memory-web)
- Maxwell Neely-Cohen: [Century-Scale Storage](https://lil.law.harvard.edu/century-scale-storage/)
- Rafael Lozano-Hemmer: [Best practices for conservation of media art from an artist's perspective](https://github.com/antimodular/Best-practices-for-conservation-of-media-art)
- Luis D Rivero Moreno: [Art On The Chain? On the possibilities of new media art preservation on the Web3](https://www.tandfonline.com/doi/full/10.1080/14626268.2024.2348035)
- Primavera De Filippi, Peter Bauman: [Protocol Art and World Building](https://www.lerandom.art/editorial/living-aesthetics-a-grammar-of-protocol-art-and-worldbuilding)
- Matteo Pasquinelli: [Three Thousand Years of Algorithmic Rituals](https://www.e-flux.com/journal/101/273221/three-thousand-years-of-algorithmic-rituals-the-emergence-of-ai-from-the-computation-of-space)
- Ville-Matias Heikkilä: [PermaComputing Wiki](https://permacomputing.net/permacomputing/)
- Aymeric Mansoux: [Permacomputing Aesthetics](https://monoskop.org/Permacomputing_Aesthetics)
- Adrien Cornelissen: [Permacomputing, ephemeral trend or lasting phenomenon?](https://hacnumedia.org/en/permacomputing-ephemeral-trend-or-lasting-phenomenon/)

View some relevant, selected parts of the research texts at the [quotes](https://github.com/stc/onchain-art-residency/blob/main/assets/research-quotes.md) section of the repository. 