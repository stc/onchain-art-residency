# Onchain Art Residency
Resources for [Origin Of Primary Source](https://padimai.net/onchain-artist-residency/) Onchain Artist Residency

## Summary
The artistic research throughout the residency period proposes the creation of a living network of generative artworks, inspired by mnemonic devices, mathematical patterns and early computer art. The artworks are stored on-chain, based on a pre-defined set of rules, that are combining blockchain specific metadata, derived from a custom cryptographic hash and the user’s interactions. Within the project, the blockchain is not primarily used to store artworks, but it stores the conditions from which artworks can continually emerge. Rather than defining a single visual or audiovisual output, the initial seed of on-chain instructions describe procedures that remain intentionally open to interpretation, that can be accessed via different forms of media: audiovisual software, mechanical plotter drawings, kinetic installations or performative choreographies and any other medium that can produce new manifestations while preserving the underlying conceptual structure.

## Background

The methodologies of this proposal build upon my previous workshops on generative art, procedural drawing and computational thinking. Based on traditions established by 20th century artists _Sol LeWitt, Yoko Ono, Brian Eno, Vera Molnar, Manfred Mohr_ and the likes, the intended artwork incorporates concepts from the history of instruction-based art, mathematical diagrams and simulations, systems thinking, with a focus on protocol design and the beauty of algorithmic structures. Beyond its aesthetic concerns, the project also draws on the traditions of mail art, net art, and early software art, particularly in its use of alternative modes of distribution that exist outside the conventional gallery ecosystem. By combining blockchain technology with net art and the possibility of redeemable physical artworks distributed by mail, the project explores resilient alternatives to mainstream models of exhibiting and collecting digital art. These experimental approaches prioritize procedures and experiences over fixed objects, allowing the works to exist through repeated execution and reinterpretation across different media and contexts. Much of today’s digital preservation focuses on storing files: images, videos, executable code, or metadata. Yet digital artworks often become inaccessible despite their files remaining available. Websites disappear, dependencies become obsolete, programming languages evolve, and software requires increasingly complex emulation to be experienced. The proposed artwork asks a different question: What if the piece of art that needs preservation is not the artifact, but the method of producing it?  

In contrast to the current instability of NFT marketplaces, this project proposes an alternative approach to the preservation of digital artworks: storing generative algorithms directly on-chain and developing open-source software capable of interpreting these algorithms into visual representations. 

In the case of the proposed work, there is no third party participant involved in the archival process, only the blockchain itself, in the form of a smart contract. The methods for interpreting these pieces are made publicly accessible and reproducible through a set of open-source software components. While the artworks themselves exist on-chain in different forms of pseudocode representing their instruction sets, the processes that transform these instructions into aesthetic experiences can continue to evolve. By using a human readable pseudocode that in its nature closer to poetry than computer code, any future interpreters can perform these instructions, including programming languages, large language models, human or nonhuman performers. Each execution of the artwork becomes another mirror of the original instruction, resulting in structurally faithful transformations, as “the graph” continuously expands as new interpretations reference previous ones.

Another aspect of the artwork is an intended choice of working with the limits and constraints of the blockchain in terms of storage size and the way archived data is associated with memory. As opposed to contemporary mainstream computational culture, where the motivation of production lies in concepts like infinite growth, consumerism and accelerating progress, the situated alternative proposed here is focusing on simplicity, resilience and the practice of long term preservation, using completely transparent, decentralized infrastructures.

## Subdivision Drawings

The artwork I was working on for the residency is a generative experiment, built from a collection of recursive geometric subdivision structures. In the series, each piece is associated with a unique number, that is derived from the blockchain, at the time of the minting (creation) of the artwork. This seed deterministically controls the layout, colors, and behavior of its animation. The artwork begins with an empty canvas and repeatedly cuts each region into smaller rectangles. Some final pieces move, blink, or respond with sound, turning the static structure into a living drawing.

![SUB-DIV-DRAW-001](assets/sub-div-draw-001.png)
![SUB-DIV-DRAW-002](assets/sub-div-draw-002.png)

As part of the residency, I developed a working prototype of Subdivision Drawings, which can be tried [online here](https://entangled.tools/subdivision-drawings/). This version is implemented on the [Ethereum Sepolia testnet](https://sepolia.etherscan.io/address/0xc591ca2b5ee9B5b0BB2F497816ebD341Bd94C68C), and all the preview SVGs, the live animations with the sounds and the pseudocode are derived directly from the smart contract, there is no external server involved in storing any parts of the project.

As an important concept within the project, the distributed ledger is not primarily used to store the outcome of the artwork, instead it stores the conditions from which different interpretations can continually emerge.

Rather than defining a single visual or audiovisual output, the initial score is stored on-chain as a pseudocode of instructions that describes the procedures needed to realize the artwork. This way, "Subdivision Drawings" remains open to future interpretations through different media and languages, even when today’s browser implementations become outdated.

An example pseudocode, derived from the artwork:

```
SUB-DIV STRUCTURE #15

Start with an empty canvas.

Colors

- Use #000 as the primary and #ffb000 as the background color for the composition elements.

- Reserve 4.00% of the shorter canvas side as an inset on every edge; subdivide and animate only the inset rectangle.

- Draw each rectangle with a 0.10% of the inset rectangle's shorter side contour in the contrasting palette color.

- Outline the inset rectangle with a one-pixel contrasting border.

- Large pieces (at least 2% of the inset composition area) show their zero-based leaf index in the contrasting color. 1.33% of the inset rectangle's shorter side contrasting label at the top-left.

Steps

1. Fill the canvas with the selected palette background color.

2. Inside the inset rectangle, cut once with a horizontal or vertical line, chosen with equal probability, between 10% and 90% along its length. The first piece gets palette primary and the second piece gets palette background.

3. Keep cutting. Each rectangle is cut across its shape: wider than 1.25 times its height, a vertical line 50% of the time; taller than 1.25 times its width, 10%; otherwise 40%. If that direction would leave a side too short, cut the other way.

4. Cuts below the first one land near an edge, not in the middle: 2% to 10% or 90% to 98% along the cut. This leaves one large piece beside narrow pieces.

5. The two sides of the first cut are always cut once more. After that, each rectangle has a 96% chance of being cut again; otherwise it is a final piece. Stop at depth 8.

6. No piece is thinner than 0.6% of the inset rectangle's shorter side. Rectangles too small to cut in either direction stay whole.

7. Color each final piece with the palette primary or background color.

8. Draw each final piece over the background in leaf order with a 0.10% of the inset rectangle's shorter side contrasting contour.

9. Immediately after each piece at least 2% of the inset composition area, draw its zero-based leaf index in an adjustable 1.33% of the inset rectangle's shorter side contrasting label at its top-left corner. This puts the label one z-order step above its piece and below subsequent pieces.

Optional Improvements
- About 65% of sufficiently tall pieces move vertically, upward or downward, with a randomly selected top or bottom edge deforming.

- Vertical movement waits 5 to 12 seconds between actions and rests frequently; movement eases to a stop rather than bouncing.

- Moving edges resize toward signed targets, waiting 12 to 24 seconds between changes and holding their reached size without oscillation.

- Leaves are grouped by side and horizontal band. Groups occasionally move 3% to 30% of the canvas width for 0.35 to 1.2 seconds, then ease to a stop; groups wait 7 to 15 seconds and wrap horizontally.

- On the first click, up to five moving pieces make a slow 25% to 45% movement over 1.2 to 3.2 seconds; each later click regenerates the composition and starts the same movement immediately.

- Other pieces blink deliberately, and movement/blink events make short sounds.

```


## Selection of relevant examples of rulesets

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


## Notes on Related Art Practice

### Sol Lewitt: [Paragraphs on Conceptual Art](https://mma.pages.tufts.edu/fah188/sol_lewitt/paragraphs%20on%20conceptual%20art.htm)

- In conceptual art the idea or concept is the most important aspect of the work.  When an artist uses a conceptual form of art, it means that all of the planning and decisions are made beforehand and the execution is a perfunctory affair. The idea becomes a machine that makes the art. This kind of art is not theoretical or illustrative of theories; it is intuitive, it is involved with all types of mental processes and it is purposeless.

- Logic may be used to camouflage the real intent of the artist, to lull the viewer into the belief that he understands the work, or to infer a paradoxical situation  (such as logic vs. illogic). Some ideas are logical in conception and  illogical perceptually. The ideas need not be complex. Most ideas that are successful are ludicrously simple. […] Ideas are discovered by intuition.

- The plan would design the work. Some plans would require millions of variations, and some a limited number, but both are finite. Other plans imply infinity. In each case, however, the artist would select the basic form and rules that would govern the solution of the problem. After that the fewer decisions made in the course of completing the work, the better.

- Conceptual art doesn’t really have much to do with mathematics, philosophy, or nay other mental discipline. The mathematics used by most artists is simple arithmetic or simple number systems. The philosophy of the work is implicit in the work and it is not an illustration of any system of philosophy.

### Olia Lialina: [Interview in RightClickSave](https://www.rightclicksave.com/article/an-interview-with-olia-lialina)

- A single file or a folder that can become an original and its copies is not what constitutes my artworks, but all the things that happen when they are travelling through the network of people and their computers.

- All of this is about naming and renaming things because, in a way, none of these things exist. They’re zeros and ones. To give them shape, you have to find words, and these words are very powerful.

- Almost everything we see is actually JavaScript. There are browsers everywhere; you just don’t see that they are browsers. But the web as a medium means something else. It’s a channel where you can express yourself, where you control communication and make decisions. And it’s not only a channel, but an environment that you can build yourself. Technically, all of this is still possible, but it has completely disappeared from our attention.

## Notes on Language and memory

### Daniel Temkin: [esoteric.codes](https://esoteric.codes/)

- Banal ideas can be rescued by carrying them out with precision, or even through increased repetition, as it is hard for us to understand even relatively immediate repercussions of our actions in the logical space, bringing us again and again to unexpected places.

- We might think of languages as being software-like themselves, but this is not quite right; they’re more immaterial than software. Languages are lists of rules about how to interpret combinations of symbols, that sometimes are used to write programs. They are more like a(n Oulipean) field of potential software; tools that can be used in infinite different ways but have their own logic of getting to that goal.

- The machine always “performs” the same piece of code the same way: the speaking of the code and performance of it become flattened. This is opposed to work such as the Fluxus event scores, which leave room for interpretation. Yoko Ono’s Fly (with the single instruction “Fly”), evokes many different things, leaving nothing specific for the “performer” of the score — that performer might be a reader, for whom an imaginary performance is invoked, or perhaps someone actually trying to physically interpret it. Esolangs, however, re-open this possibility in the score. Because they are open-ended systems, the writing of programs within the language becomes the space for this interpretation. They are experiential — you have to program in a language in order to understand it, it’s not something to be passively received. […] The audience must actually write code in them for the weirdness and beauty of these languages to become clear.

- Esolangs can be understood as art, but *not as a form of digital art*: “they’re made up of *concepts*, and these concepts would exist even if our computing equipment wasn’t electronic, or wasn’t digital, or if we didn’t have computing equipment at all. It’s just that having computing equipment makes it a lot easier to design and experience these programming languages.” The rules are the work, and the fact that these rules produce runnable code is secondary.

- If instruction-based techniques become art through intentional non-utility, programming languages become theoretical or esoteric through similar means; they give up practicality in the pursuit of exploration and experimentation. Since it is not easy for us to use them to program, we’re forced to take a step back and consider why the language is this way, what the work is saying.

### Kei Kreutler: [Artificial Memory](https://summerofprotocols.com/artificial-memory-web)

- In contrast to the idea of natural memory, artificial memory involves using aids to help us remember. These include internal aids like memorization techniques that enrich personal memory and external aids like encyclopedias that enrich societal memory. The earliest known artificial memory includes practices like Chinese room mnemonics, associating spaces with concepts, and Australian Aboriginal songlines, associating verses with landscapes.

- The act of remembering your path through the digital labyrinth is a way of changing perception. Though we leave behind innumerable traces, it has become commonplace to forget the source, origins, or authenticity of the information we carry. […] To navigate these unusual and innumerable traces we’ll need different sensibilities.

- We can differentiate between memory stored within an archive and memory that involves engagement, exploration, and retrieval from that archive. These two types can be described as latent memory and living memory, respectively. Latent memory refers to experiences that have the potential to be recalled and shared. On the other hand, living memory refers to experiences in the process of being recalled and shared. Latent memory can be accessed, but it’s living memory that is actively transmitted.

- Living memory is closely linked with lore, the stories cultures carry. Like lore, living memory evolves in relationship with humans, landscapes, and agents, and living memory must be enacted in time. Living memory is about the interruption in the archive.

- New technology reinforces our tendency toward an associative view of the world over a taxonomic one, even though the ordering principles of this technology are—for now—inherited from human perspectives.

- Orientation enables navigation based on partial cues, feelings, and hints within an environment, without presuming complete situational awareness. This environment might be characterized by spatial non-contiguity and temporal asynchrony in relation to the participant, and the associations themselves can also be noncontiguous and asynchronous. These associations do not need pre-established relationships, as though unveiled through scientific classification. Instead, orientation generates connections between the elements it associates.

### Maxwell Neely-Cohen: [Century-Scale Storage](https://lil.law.harvard.edu/century-scale-storage/)

- With digital storage there will always be two separate but equal battlefields of maintenance to consider: maintenance of the digital holdings and software environments in which they live, and the simple physical maintenance of the hardware and architecture that contain them. Every technology and methodology we discuss keeps these sorts of principles in mind, that solutions are never singular (not should they be). But we still try to analyze how their design and nature stacks up against the rigors of a hundred-year scale. How they might each deal with the savage threats a century may bring.

- Part of the reason books have the capacity to last over a century or even a millennium is that eventually they have to be reprinted. Fragility, and the culture it creates, can be an asset in inspiring the sort of care necessary for the long term. A system that seeks the indestructible or infallible has the potential to encourage overconfidence, nonchalance, and the ultimate enemy of all archives, neglect.

- The cloud requires trust. Assessing the cloud from the perspective of century-scale storage is less about the technical abilities and configurations on offer than about organizational structures, and even values. Right now, the dominant cloud storage options are exclusively administered by companies. 

- A brief look at historical sites around the world demonstrates the possibilities of not only physicalizing treasured digital archives, but of turning them into architecture, or using the architecture that surrounds them in ways that can enhance the possibility of century-scale survival. Computers are made of rocks, after all. Maybe we should be reversing the process and writing source code in stone, engraving our most important functions into walls.

- Fully blockchain-based systems, where each new piece of data gets added to the end of a chain that is then replicated in every instance and every node, have a complete “persistence mechanism.” The entire record of data is stored in an immutable, decentralized ledger across multiple nodes, ensuring transparency but consuming significant storage due to the entire transaction history existing at every point. Because this mechanism is not viable for the storage of any large amounts of data, most cryptocurrency-based storage solutions rely on contract-based persistence mechanisms, often used in so-called “smart contracts,” and thus store only essential data directly within the contract. This approach avoids the replication of the entire blockchain history.

- We can imagine an alternate decentralized storage technology that doesn’t relate to cryptocurrency at all and still arrive at the real evaluative question present here: that of centralization versus decentralization in archival practices itself. [...] The most pressing question for decentralized storage services is: Can they inspire care?

- Resilience over time is not something that can be designed at the moment of inception and then forgotten. Century-scale storage requires a watchful eye that can adapt to new threats, to new paradigms, to that which could not be previously imagined. The goal of century-scale storage must be to preserve that which we have created so that others, those we will never meet, may experience their intricacies and ecstasies, their capacities for enlightenment. 

## Notes on Protocols

### Rafael Lozano-Hemmer: [Best practices for conservation of media art from an artist's perspective](https://github.com/antimodular/Best-practices-for-conservation-of-media-art)

- Study instruction-based art, in particular Moholy-Nagy “Construction in Enamel 2”, his 1923 painting reportedly ordered over the telephone, and then study the instructions of established artists who pushed and are pushing the boundaries of the art of instructions like Sol LeWitt, Felix González Torres and Tino Seghal. Citing these precedents, and Duchamp of course, will immediately relax the concerns that may arise with your own work’s materiality because this discussion already has been happening in the artworld for a hundred years.

- Write a manual with the following parts: i) a “meta” narrative describing the key concepts and elements of the piece and how it works; ii) a detailed set-up procedure, including pictures of example installations, wiring diagrams, museographic notes such as desired lighting or acoustic conditions, sample layouts showing what is and is not allowed; iii) maintenance section on how to clean the piece and turn it on and off; iv) preservation section with the Bill of materials, all schematics, comments to the code.

- Versioning should end with the death of the artist unless you leave specific instructions on what you need your estate to accomplish (like Gonzalez-Torres did).

### Luis D Rivero Moreno: [Art On The Chain? On the possibilities of new media art preservation on the Web3](https://www.tandfonline.com/doi/full/10.1080/14626268.2024.2348035)

- New mediators (or gate-keepers) of the art market in the digital environment, in the form of a multitude of platforms that encourage the production, minting, distribution and sale of works in the form of NFTs, offer little or no information regarding the conservation protocols of the art that is part of them. Beyond the traceability of the transactions, the works themselves are barely referenced in the form of links. Curiously, many of these links appear prematurely broken or misleading. Platforms don't show, among their goals, any preservation interest, and, of course, there is no trace of any conservation laboratories or a team in charge of such tasks. Nor have they fed this debate even theoretically. The option of conserving the works remains forgotten.

- Undoubtedly one of the biggest problems that new media art has faced in recent times is the lack of clear responsibilities in the preservation of the artworks. These problems have been largely caused by the absence of a unique, verifiable and authenticable piece of work due to the dynamic, changing and obsolescent nature of this type of creation.

- Most platforms devoted to buying and selling NFTs ensure ownership over the encrypted token on the blockchain, a piece of information that barely refers to the transaction itself, but does not contain the artistic work it refers to. The artwork as such is not acquired by the buyer, so neither party has any responsibility for it. Originality and verifiability can only be traced in the transaction data. This might lead to new problems of preservation: focusing on the token itself, the artwork might be condemned to a secondary position. The information, encapsulated in the form of data and metadata, refers to variable characteristics, from the more basic technical aspects to contextual ones. Most of them are not mandatory and sometimes not mentioned at all in the smart contract.

- For resolving that situation, the most logical solution might be allocating and containing the works as such in the NFT itself.

- However, technical and economic constraints explain that the files contained in the NFT, in the form of code, text or images, should have a very small size. The minting of the token would be not feasible in terms of its consumption of energy and economic resources in bigger sizes.

- These constraints make it difficult for all types of projects to achieve the de facto goal of being fully hosted on the chain. Only low-quality images, mainly those associated with what has come to be called ‘pixel art’, would have a place in the *smart contract*. Also, generative works, considering that codes require little size to be written.

- Beyond the consistent improvements in the potential survival of works hosted on-chain, preserving the information itself does not ensure the future accessibility of the works. This is because the absence of adequate knowledge of the social, cultural and technological context, as well as the impossibility of using the mechanisms and software associated with the decoding and decryption of information could ultimately make it impossible to understand the meaning of an artwork.

- The possibilities of storing works on-chain are undoubtedly, despite all that has been said, the best solution among those offered by the protocols on the Web3. This technique is far more robust as it stores the information in a single token and does not dismember the work in data, metadata and other types of external documents.

- Beyond that, it is necessary to consider blockchain a major step in the whole process of privatization of culture. As well as a paradigm of an individualized and fragmented culture. The efforts needed to preserve art are now mainly personal, concerning specifically every user or collector. Culturally, this fractalization or atomization of efforts makes even more difficult the current challenges.

### Primavera De Filippi, Peter Bauman: [Protocol Art and World Building](https://www.lerandom.art/editorial/living-aesthetics-a-grammar-of-protocol-art-and-worldbuilding)

- Tracing art’s route to life means examining two dominant strands of contemporary making, protocols and worlds. We define protocols loosely as a set of rules that produce an artifact. So what does that make a world? There are different theories relating protocols to worlds. But the way we see it, a protocol becomes a world when its rules begin describing entire environments rather than singular entities. That said, all protocols have loose worlds, the halos surrounding them, all the activity they gather, much beyond the artist's control. Still, worlds proper are different; they are intentional and traditionally written into protocols.

- World protocols establish the environment and the conditions (e.g., the physics, the economy, the social norms, the broader ecology) under which other biological and digital entities can operate. The Ethereum blockchain, for instance, is a world protocol populated by a variety of agents known as smart contracts operating according to the same underlying rules and economy.

- The art object’s dematerialization had many culprits last century: cybernetics, twentieth-century horrors, Fluxus, Lippard. But perhaps that trend hit a local top some time during or shortly after the pandemic. Because art is rematerializing after decades of being enticed deeper into digital spaces. The symptoms are everywhere, including a cottagecore, romanticization of craft, physicality and presence, along with a reflexive disgust at AI slop.

- Worlds are our vehicle there. According to Helen Palmer and Vicky Hunter, “Worlding is informed by our turning of attention to a certain experience, place or encounter and our active engagement with the materiality and context in which events and interactions occur.” Worlds and experience are intertwined.

### Matteo Pasquinelli: [Three Thousand Years of Algorithmic Rituals](https://www.e-flux.com/journal/101/273221/three-thousand-years-of-algorithmic-rituals-the-emergence-of-ai-from-the-computation-of-space)

- Algorithms are not confined to mathematics … The Babylonians used them for deciding points of law, Latin teachers used them to get the grammar right, and they have been used in all cultures for predicting the future, for deciding medical treatment, or for preparing food … We therefore speak of recipes, rules, techniques, processes, procedures, methods, etc., using the same word to apply to different situations. The Chinese, for example, use the word shu (meaning rule, process or stratagem) both for mathematics and in martial arts … In the end, the term algorithm has come to mean any process of systematic calculation, that is a process that could be carried out automatically. Today, principally because of the influence of computing, the idea of finiteness has entered into the meaning of algorithm as an essential element, distinguishing it from vaguer notions such as process, method or technique.

- The paradigm of computational space or self-computing space shares common roots with the studies of the principles of self-organization that were at the center of post-WWII cybernetics, such as John von Neumann’s cellular automata (1948) and Konrad Zuse’s Rechnender Raum by (1967). Von Neumann’s cellular automata are cluster of pixels, perceived as small cells on a grid, that change status and move according to their neighboring cells, composing geometric figures that resemble evolving forms of life. Cellular automata have been used to simulate evolution and to study complexity in biological systems, but they remain finite-state algorithms confined to a rather limited universe.

### Ville-Matias Heikkilä: [PermaComputing Wiki](https://permacomputing.net/permacomputing/)

- Permacomputing asks the question whether it is possible to rethink computing in the same way as permaculture rethinks agriculture. Permaculture is the science and practice of creating semi-permanent ecosystems of nature. The resilience of any such ecosystem is equal to its diversity and interconnectedness. Permaculture design is a system of assembling conceptual, material and strategic components in a pattern which functions to benefit life in all its forms. It seeks to provide a sustainable and secure place for living things on this earth.

### Aymeric Mansoux: [Permacomputing Aesthetics](https://monoskop.org/Permacomputing_Aesthetics)

- When we talk about permacomputing aesthetics, it is not just about technical implementation, or about countering a broken maximalism with an exact opposite, such as an equally broken minimalism. It is about reimagining, dreaming, and experimenting with alternative ways of engaging with computer and network technology. Artists, designers and cultural workers are often praised for their capacity to communicate, illustrate and raise awareness around social issues. It is up to us to begin to critically examine the ways we are dependent on the ICT industry, to rethink the ways in which they produce things, and to begin to address this on a practical and concrete level in our fields. Reflecting on the broken relationship between the technical and the aesthetic in the techno-aesthetics of maximalist computational works, and because we believe that the core of the problem lies in this deceptive promise of unlimited computational resources fueling all sorts of potential futures, we believe that a discussion of the grounding, and material limits and constraints of cultural production could be a promising site of activation. 

- What distinguishes permacomputing from other approaches is the way in which it makes constraints visible and usable through its connection to material circumscription. The qualities of materials are also a driving force through which aesthetic choices are made, as much as how the aesthetics are produced through the selection of specific material maxima, so as to reflect environmental and cultural values. These choices might include: working with e-waste, working with limited availability of hardware and energy, using small files and low network bandwidths, considering computing devices as heirlooms, using natural materials, repairability or designing with local, regional and subcultural aesthetics and materials in mind. 

-  In art, design and cultural works, it may now be apparent that as much as permacomputing truly values the design constraints as playful and creative, they also act as visible barricades, blockades, and pickets to express and make tangible the contemporary struggles that should not be ignored in the creation of these works. However, permacomputing aesthetics should not be misunderstood as belonging to an aesthetics of obstruction, for it is less concerned with the performative and symbolic dimension of its approach, and is instead rooted in questioning the nature of its underlying process and the generative insecurity of its awkwardness. For this reason, we believe that the aesthetics of permacomputing works always serve as an entry point to make visible and understand a situated intention in the creative process.

### Adrien Cornelissen: [Permacomputing, ephemeral trend or lasting phenomenon?](https://hacnumedia.org/en/permacomputing-ephemeral-trend-or-lasting-phenomenon/)

- Beyond its critical dimension, permacomputing stands out for its capacity to reconfigure contemporary digital aesthetics. In an era of technomaximalism promoted by digital giants — enabled by graphic engines such as Unreal Engine or Unity and an entire arsenal of tools — it proposes a counter-model. Here, aesthetics are never dissociated from technique: visual and sonic forms emerge from conscious, often constrained technological choices that reject the logic of always more. [...] It is a way of decoupling from dominant aesthetic norms and opening the imagination to other possibilities.