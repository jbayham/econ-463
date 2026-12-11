# Module 7. From input-output analysis to computable general equilibrium

[Lecture slides](slides.html) · [Worked examples](reader.html) · [Reader PDF](reader.pdf) · [Fish order in R](R/fish-order.R) · [Balanced teaching SAM](data/vietnam-2023-teaching-sam.csv)

**Lecture opening.** Start with the hiring question from Module 6’s Kentucky battery plant, then revisit event spending with the Melbourne Grand Prix. Compare the IO-based and CGE estimates of Victorian gross state product under equivalent spending assumptions. Follow with refugee assistance in Rwanda, U.S. carbon-tax rebates and Vietnam’s Pacific trade agreement. The reader adds a fifth case on earthquake preparedness in Portland. In each study, identify the shock, who can respond and the outcome measured against the baseline. [Five applications and their sources, reader p. 15](reader.html#cge-applications)

**Two-sector teaching example.** A cooking show raises a household’s preferred fish spending share from 30% to 35%. Follow its choice on the old budget line, then solve for a fish price and wage at which both goods markets clear. Firms use CES production with a labor–capital elasticity of 0.5. The household uses the unit-elastic CES case. Slides 19–22 work through trial labor allocations, graph the fish gap, and read the closed-economy solution in R. Slides 23–32 introduce the four-fish export contract and the tax-financed school purchase, then trace how each changes the gap and its root. [Root-finding walkthrough](reader.html#follow-the-root). [Closed economy in R](R/cooking-show.R) · [Trade and school meals in R](R/cooking-show-extensions.R) · [Worked example](reader.html#two-good-economy)

**Vietnam application.** A foreign buyer orders another 1,000 kg of processed fish from Vietnam each week. If the processor hires more workers and everyone already has a job, where do those workers come from? Once wages and goods prices adjust, can households afford more than before?

Use the **seven 2023 Vietnam sectors** from Module 6. The Vietnam IO and CGE comparisons use the same benchmark with purchases split by origin (LO6). Carry the same export order through those comparisons. Module 8 takes up regionalization and policy evaluation. The [reader](reader.html) explains the assumptions behind the Vietnam application.

## Working through the fish order

### 1. Run the order through the familiar IO model

Ask students to predict the first purchases by food processors and the next round of supplier orders. In demand-driven IO, producers can obtain the required inputs at benchmark prices. In CGE, an additional worker in food processing has to come from somewhere. Introduce labor scarcity first, then the distinction between a money wage and its purchasing power.

Processed fish enters **food, beverages and tobacco** as a final export order. Fishing enters **agriculture, forestry and fishing** and receives supplier demand through the input coefficients. Use the food sector’s average production recipe and explain that aggregation limits what we can infer about an individual fish processor.

Keep the order fixed in **physical units**. At 52 weeks it adds 52,000 kg per year. At a benchmark producer price of $p_0$ VND/kg, its annual value in the SAM is $52{,}000\,p_0/10^{12}$ trillion VND. For example, an illustrative 100,000 VND/kg gives **5.2 billion VND per year**, or **0.0052 trillion**. Run the open IO calculation in the [Module 7 R exercise](R/fish-order.R) with that benchmark value in the food entry and the domestic input coefficients from the teaching SAM. Give CGE the same benchmark-price quantity increment and let its value at new prices change. Report changes in million or billion VND so a small national shock remains visible.

### 2. Follow the money from production back to demand

Extend the Module 6 sectors to a teaching social accounting matrix (SAM). The seven groups are agriculture, forestry and fishing / mining and utilities / food, beverages and tobacco / other manufacturing / construction / trade, transport and storage / other services. On paper, follow a processor’s wage payment through the labor account to the household. Follow part of that income through taxes to a government purchase. Read each payment in the payer’s column and the recipient’s row. Locate foreign purchases of Vietnamese goods and Vietnamese payments for imports.

Start from the full IFPRI SAM for factor and institutional payments. The [Module 6 aggregates](../06-input-output/data/vietnam-2023-accounts.csv) supply output and selected shares. Pool the household accounts and labor categories, document where land returns enter fixed-factor income, and reconcile enterprise income, transfers, taxes, and the original saving and investment flows. Construct a **balanced static teaching benchmark** consistent with the simplifications below. Use common domestic input coefficients and benchmark prices for the two model runs.

### 3. Introduce the decisions that determine prices and quantities

| Account or market | Rule for the teaching model | Question for students |
| --- | --- | --- |
| Production and intermediate goods | Keep intermediate requirements per unit of output fixed. Within value added, firms choose labor and capital services at their relative prices. Use a documented benchmark model’s production specification and substitution elasticities where available. | Which input requirements still come straight from IO? Where can a producer substitute? |
| Labor and capital | Fix total national labor and each sector’s capital stock in the short run. Labor moves between sectors at a common wage. Returns on capital can differ across sectors. | If food-sector employment rises, what must happen to employment in the other six sectors combined? |
| Household | One household receives all factor income, includes the fixed net transfer from abroad in its budget, pays taxes, and spends all disposable income. Use fixed expenditure shares, the Cobb–Douglas case of CES utility. Quantities purchased respond to prices. Abstract from saving and investment decisions. | If the food price rises, how much food does a fixed share of the budget buy? |
| Government | Fix the quantities of goods and services government buys and balance its budget. The proposed rule from the questionnaire is a lump-sum household tax that covers the purchase bill, net of any other retained tax revenue. | If the government’s basket gets more expensive, whose disposable income changes? |
| Foreign trade | Hold the net foreign transfer at its benchmark value. Increase food exports by the specified physical order and keep other export quantities fixed. Import quantities adjust as firms produce and households spend. In the first run, each industry's domestic and imported input requirements per unit of output stay in their benchmark proportions. | How can a processor buy more imported inputs even if it uses the same recipe per unit of output? |

Have students write $\sum_i L_i=\bar L$ and $p_i c_i=\alpha_iY_d$, where $\alpha_i$ is the household’s benchmark spending share and $Y_d$ is disposable income. Use **real household consumption** as the household outcome. Divide disposable income by the cost-of-living index for these preferences, with the benchmark index equal to one. This captures wage income, capital income, taxes, and purchasing prices in one measure. Use the real wage as a bridge to Module 4.

### 4. Recover the benchmark before changing the order

Supply the equations and solver in R. Students trace a payment and write the labor and household-budget conditions on paper, then reproduce benchmark output, relative prices, and spending in R. Have them inspect residuals for one goods market, national labor use, the household budget, and the government budget. Check the external account in the benchmark and both runs. At each run’s prices, import payments equal export receipts plus the fixed net transfer from abroad. A negative transfer is a net payment abroad. Express all three amounts in the same price unit across runs. The SAM supplies cost and expenditure shares. A single benchmark does not identify substitution elasticities.

### 5. Run the fish order with fixed sourcing, then let processors switch suppliers

**Main run.** Apply the fish order with the foreign transfer fixed and imports free to adjust. If food processors expand output by 1%, their imported input quantities rise by 1% under the fixed recipe. Economy-wide imports also reflect what happens in other industries and what households buy. Compare IO and CGE changes in sector output at **common 2023 prices**. Ask where processors found workers, whether domestic buyers reduced their purchases, and what happened to real household consumption.

**Extension.** Repeat the same order from the same benchmark. Now let food processors choose between domestic and imported varieties of an intermediate input as their relative prices change. Agricultural inputs provide the example students saw in Module 6. Keep the required amount of the composite input per unit of output fixed. Ask students to compare the imported share of that input and the orders received by Vietnamese suppliers across the two runs. Here firms choose their sourcing shares at equilibrium prices. The foreign transfer, export order, factor endowments, and other industries’ sourcing rules stay the same.

Keep policy interpretation and a regional SAM for [Module 8](../08-policy/README.md). PS 4 design can follow the deck.

## Preparing the numerical example

Find a documented 2023 producer-price equivalent for the fish order or label the illustrative price above. Calibrate the extension to the food sector’s benchmark purchases of domestic and imported varieties. Verify the sourcing elasticity separately from the labor–capital substitution elasticity. The [IFPRI dataset](https://doi.org/10.7910/DVN/9EHOYK) lists the SAM and household populations. If a suitable elasticity is unavailable, use unit substitution (Cobb–Douglas) as a stated teaching assumption and check sensitivity. Use a common numeraire across runs, such as the import price index. Construct the balanced teaching SAM and test that both specifications recover it before quoting numerical CGE results.

## Reading anchors

- Hewings §7.2, printed pp. 52–54 and fig. 7.4, traces income and expenditure across accounts. §7.4, pp. 55–57, distinguishes hiring an employed worker from drawing someone into employment. §8.1, p. 60, motivates relaxing IO assumptions. [Regional Input-Output Analysis](https://researchrepository.wvu.edu/rri-web-book/10/)
- IFPRI (2025), *2023 Social Accounting Matrix for Vietnam*. Table 1, p. 4, identifies payments. Table 8, p. 25, reports national accounts in trillion VND. Use both when reconciling the teaching benchmark. [Data paper](https://hdl.handle.net/10568/176250) · [Dataset](https://doi.org/10.7910/DVN/9EHOYK)
