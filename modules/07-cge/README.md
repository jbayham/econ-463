# Module 7. From input-output analysis to computable general equilibrium

[Lecture slides](slides.html) · [Worked examples](reader.html) · [Reader PDF](reader.pdf) · [Closed economy (R)](R/cooking-show.R) · [Intermediate inputs (R)](R/cooking-show-extensions.R)

**Lecture opening.** Start with the hiring question from Module 6’s Kentucky battery plant, then revisit event spending with the Melbourne Grand Prix. Compare the IO-based and CGE estimates of Victorian gross state product under equivalent spending assumptions. Follow with refugee assistance in Rwanda, U.S. carbon-tax rebates and Vietnam’s Pacific trade agreement. The reader adds a fifth case on earthquake preparedness in Portland. In each study, identify the shock, who can respond and the outcome measured against the baseline. [Five applications and their sources, reader p. 15](reader.html#cge-applications)

**Two-sector teaching example.** A cooking show raises a household’s preferred fish spending share from 30% to 35%. Follow its choice on the old budget line, then solve for a fish price and wage at which both goods markets clear. Firms use CES production with a labor–capital elasticity of 0.5. The household uses the unit-elastic CES case. Slides 19–22 work through trial labor allocations, graph the fish gap, and read the closed-economy solution in R. Slide 23 compares the short-run result with elastic labor supply and with mobile labor and capital in the long run. Slides 24–25 [compare output, value added, employment and pay with IO measures](reader.html#cge-outcomes). Slides 26–31 [measure household welfare](reader.html#household-welfare) when capital can move between industries. [Root-finding walkthrough](reader.html#follow-the-root) · [Closed economy in R](R/cooking-show.R) · [Worked example](reader.html#two-good-economy)

**Intermediate inputs, slides 32–39.** Run section 1 of [Intermediate inputs (R)](R/cooking-show-extensions.R). Each firm buys from the other. Use the SAM on slide 33 to trace the two purchases of 10 each and explain why gross sales are 120 while value added is 100. [Reader p. 19](reader.html#ces-inputs) derives the second CES function and the input demand rule.

On slide 39, read the columns of `input_comparison` in pairs. The household starts with 30 fish in both models. After the show it buys 31.552 fish without intermediate inputs and 33.003 with them. How much of each increase comes from new production?

**Later extensions.** Sections 2 and 3 of the same script add school purchases and then trade. [Reader p. 14](reader.html#fish-extensions) compares all four post-show solutions. [Reader p. 20](reader.html#school-trade-sams) traces the payments through the SAM.

**Optional reading.** Pages 1–10 of the [reader](reader.html) use a Vietnamese processor’s export order to compare IO and CGE results. The worked example includes the figures needed for the calculations.

## Reading anchors

- Hewings §7.2, printed pp. 52–54 and fig. 7.4, traces income and expenditure across accounts. §7.4, pp. 55–57, distinguishes hiring an employed worker from drawing someone into employment. §8.1, p. 60, motivates relaxing IO assumptions. [Regional Input-Output Analysis](https://researchrepository.wvu.edu/rri-web-book/10/)
- IFPRI (2025), *2023 Social Accounting Matrix for Vietnam*. Table 1, p. 4, identifies payments. Table 8, p. 25, reports national accounts in trillion VND. Use both when reconciling the teaching benchmark. [Data paper](https://hdl.handle.net/10568/176250) · [Dataset](https://doi.org/10.7910/DVN/9EHOYK)
