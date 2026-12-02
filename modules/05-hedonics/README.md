# Module 5. Housing, Land Use, and Hedonics

How much would a household give up for quieter nights, or a worker for a safer job? This module develops hedonic valuation first through housing choices and then through wages. It builds on household indifference and location choice in Module 4.

[Student slides](slides.html) · [Companion reader and worked examples](reader.pdf) · [Housing examples in R](R/housing-gradients.R)

## Progression of ideas

1. **Valuing amenities.** Compare a stated willingness to pay with an observed market choice. Use Tim Komarek’s Fort Collins listings to distinguish the price of a whole home from the implicit price of a single attribute. Ask whose willingness to pay a marginal price reflects when buyers sort across homes.
2. **Commuting and housing supply.** Price a shorter commute for two equal-size apartments. Use Brueckner’s budget lines to explain how rent per m² can make households equally well off at two distances when they choose floor space. Fit a gradient for whole-apartment rents in R. Compare the response to better bus access when a neighborhood can add apartments and when a density cap binds.
3. **School assignment and other neighborhood amenities.** Use Sandra Black’s two Melrose maps to choose comparable homes across elementary school attendance boundaries. Explain the role of a boundary fixed effect and interpret the price premiums in Table IV. Then compare how studies in the United States, China, Britain and Singapore use housing prices to value environmental quality, rail access and neighborhood safety.
4. **Airport noise.** Fit a noise-only and a floor-area-adjusted model on the same eight illustrative sales. Predict a price difference for a quieter home. Use the Columbus runway opening to ask which comparison over time can support a policy claim and how gains differ for renters and owners.
5. **Job risk and wages.** Compare jobs that differ in fatal injury risk, interpret a published hedonic wage coefficient and derive the value of a statistical life. Discuss what worker–firm sorting and information about risk imply for the interpretation.
6. **Assumptions and limitations.** State when a price slope reveals marginal willingness to pay. Check measurement, comparability, model sensitivity and uncertainty before interpreting a coefficient or using it to value a policy.

## Readings and teaching materials

- Brueckner, *Lectures on Urban Economics*, ch. 2, §§2.3–2.8 (commuting, production and density), and ch. 6, §6.2, pp. 116–119 (hedonic housing prices).
- Tim Komarek, *Amenities and housing valuation*, slides 3–14 and 15–25. The opening valuation questions, listing comparison and school-boundary sequence inform the instructor deck.
- Sandra Black (1999), “Do Better Schools Matter? Parental Valuation of Elementary Education,” especially Figures I–II and Table IV. [Paper](https://doi.org/10.1162/003355399556070)
- Kerianne Lawson (2021), “Airport Noise and House Prices: Evidence from Columbus, Ohio,” ch. 5 in Hall, Lawson and Shia, pp. 65–75. [Course edition](https://researchrepository.wvu.edu/rri-web-book/32/)
- Arnaud Dupuy and Alfred Galichon (2022), “A Note on the Estimation of Job Amenities and Labor Productivity,” pp. 164–169, for the conventional wage regression and the comparison with their matching model. [Paper](https://doi.org/10.3982/QE928)

## Assessment connection

Problem Set 2, questions 6–10, covers commute premiums, the housing supply response and the interpretation of hedonic estimates from Hanoi listings. The park-view practice on reader p. 6 walks through fitting log-price models, converting an indicator coefficient to a percentage and a price difference, and comparing homes within neighborhoods. Students apply those steps to road access in the assignment.
