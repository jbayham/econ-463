# Module 7. From input-output analysis to computable general equilibrium

[Lecture slides](slides.html) · [Worked examples](reader.html) · [Reader PDF](reader.pdf)

**R scripts.** Run [CGE-base.R](R/CGE-base.R) and [CGE-intermediate.R](R/CGE-intermediate.R), then open [CGE-tax.R](R/CGE-tax.R) in your editor. Complete the six numbered tasks in sections 2a and 2b before running the rest of the tax script. Each script loads earlier models from the course website if needed. To work offline, run the local files in order in the same session.

**Lecture opening.** Start with the hiring question from Module 6’s Kentucky battery plant, then revisit event spending with the Melbourne Grand Prix. Compare the IO-based and CGE estimates of Victorian gross state product under equivalent spending assumptions. Follow with refugee assistance in Rwanda, U.S. carbon-tax rebates and Vietnam’s Pacific trade agreement. The reader adds a fifth case on earthquake preparedness in Portland. In each study, identify the shock, who can respond and the outcome measured against the baseline. [Five applications and their sources, reader p. 15](reader.html#cge-applications)

**Two-sector teaching example.** A cooking show raises a household’s preferred fish spending share from 30% to 35%. Follow its choice on the old budget line, then solve for a fish price and wage at which both goods markets clear. Firms use CES production with a labor–capital elasticity of 0.5. The household uses the unit-elastic CES case. Slides 19–22 work through trial labor allocations, graph the fish gap, and read the closed-economy solution in R. Slide 23 compares the short-run result with elastic labor supply and with mobile labor and capital in the long run. Slides 24–25 [compare output, value added, employment and pay with IO measures](reader.html#cge-outcomes). Slides 26–31 [measure household welfare](reader.html#household-welfare) when capital can move between industries. [Root-finding walkthrough](reader.html#follow-the-root) · [Closed economy in R](R/CGE-base.R) · [Worked example](reader.html#two-good-economy)

**Intermediate inputs, slides 32–39.** Run [CGE-intermediate.R](R/CGE-intermediate.R). Each firm buys from the other. Use the SAM on slide 33 to trace the two purchases of 10 each and explain why gross sales are 120 while value added is 100. [Reader p. 19](reader.html#ces-inputs) derives the second CES function and the input demand rule.

On slide 39, read the columns of `input_comparison` in pairs. The household starts with 30 fish in both models. After the show it buys 31.552 fish without intermediate inputs and 33.003 with them. How much of each increase comes from new production?

**The big picture, slides 48–61.** Compare the [base model](slides.html#/graphical-solution), [intermediate inputs](slides.html#/inputs-graph) and [taxes](slides.html#/tax-graph) after the cooking show. Keep 35 workers in Fishing. Which price matches wages? Which price clears goods? Move the slider to find where both conditions hold. On slides 59–61 switch between the two taxes while keeping government purchases fixed. The reader works through the [base case on p. 22](reader.html#base-equilibrium), [input purchases on p. 23](reader.html#inputs-equilibrium) and [taxes on p. 24](reader.html#tax-equilibrium).

**Two ways to pay for government purchases, slides 40–47 and 62–70.** [CGE-tax.R](R/CGE-tax.R) compares a tax on wages earned in fishing with a tax on fish bought by the household. Both fund two units of the other good. [Reader p. 14](reader.html#fish-extensions) compares the allocations. [Page 20](reader.html#government-tax-sams) traces the payments through each SAM. [Page 21](reader.html#fish-tax-welfare) measures the change in private consumption first from introducing the wage tax and then from switching to the tax on fish purchases. [Slide 69](slides.html#/tax-ev-graph) shows equivalent variation at the original consumer prices.

**Optional reading.** Pages 1–10 of the [reader](reader.html) use a Vietnamese processor’s export order to compare IO and CGE results. The worked example includes the figures needed for the calculations.

## Reading anchors

- Hewings §7.2, printed pp. 52–54 and fig. 7.4, traces income and expenditure across accounts. §7.4, pp. 55–57, distinguishes hiring an employed worker from drawing someone into employment. §8.1, p. 60, motivates relaxing IO assumptions. [Regional Input-Output Analysis](https://researchrepository.wvu.edu/rri-web-book/10/)
- IFPRI (2025), *2023 Social Accounting Matrix for Vietnam*. Table 1, p. 4, identifies payments. Table 8, p. 25, reports national accounts in trillion VND. Use both when reconciling the teaching benchmark. [Data paper](https://hdl.handle.net/10568/176250) · [Dataset](https://doi.org/10.7910/DVN/9EHOYK)
