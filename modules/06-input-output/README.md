# Module 6. Input-Output Analysis and Regional Linkages

[Lecture slides](slides.html) · [Worked examples](reader.html) · [Reader PDF](reader.pdf) · [Vietnam Excel exercise](data/vietnam-io-exercise.xlsx) · [Vietnam R exercise](R/vietnam-io.R)

Follow the first four chapters of Hewings, then apply the model to Vietnam. Page and figure references use the [course edition of *Regional Input-Output Analysis*](https://researchrepository.wvu.edu/rri-web-book/10/). Slide 2 introduces the model. Slides 3–6 compare visitor spending at Rocky Mountain National Park, a Kentucky battery plant operating at full capacity, Boston Marathon spending, and removal of four Klamath River dams. Slide 7 follows Vietnam’s electronics exports into production abroad. Slide 8 asks students to propose a Vietnam case. Slide 9 gives the chapter outline.

**Companion reading.** Schaffer uses Georgia to explain the same accounting and modeling steps. Read pp. 48–52 alongside the steel accounts, p. 57 for the local share of an input, pp. 60–61 for changes in demand and sourcing, and pp. 64–69 and 71–72 for supplier rounds and multiplier units. These are printed pages. [Schaffer, *Regional Impact Models*, chs. 4–6](https://researchrepository.wvu.edu/rri-web-book/7/)

### 1. A regional economy · slides 10–14

Begin with the firms, workers and buyers in one region. Hewings’s example of a firm employing 2,000 people illustrates why its own payroll is only a starting point. Trace a supplier purchase and then the spending that wages make possible. Introduce industry accounts as a manageable way to record these transactions, and distinguish observing purchases from predicting them. Hewings, chapter 1, pp. 9–10. Reader p. 1.

### 2. The Keynesian and economic-base models · slides 15–23

Introduce the national expenditure identity. Follow the successive spending rounds from a \$1 million increase in exports before deriving the income multiplier. Then introduce city-forming and city-filling activities and work the 60,000 basic and 40,000 nonbasic jobs example. Distinguish the denominators of the two multipliers. Relax the strict two-sector sales pattern and introduce the information a regional purchase and sales survey collects. Reconcile the mill’s price with the buyer’s delivered price. Then use the household purchase to show how the consumer’s payment covers the good, freight and trade margins. Hewings, §§2.1–2.4, pp. 11–17. Reader pp. 1–2.

### 3. The basic regional input-output table · slides 24–27

Use Hewings’s figure 3.1 to distinguish intermediate production from final uses. In the separate five-industry numerical example in figure 3.2, read the iron-and-steel row and column. Identify the final buyers and reconcile the value of steel sold with purchased inputs and value added. Then recover the value added by the industries. Hewings, §§3.1–3.2, pp. 18–21. Reader p. 2.

### 4. Matrix algebra tutorial · slides 28–34

Introduce a matrix and its dimensions. Use small numerical examples to show addition and subtraction, multiplication by a column vector, and multiplication of two conformable matrices. Show how the inverse recovers the original vector and how this relates to the identity matrix. Then invert a two-by-two matrix to solve two simultaneous equations. Reader p. 3.

### 5. Regional coefficients and the Leontief solution · slides 35–41

Use a two-industry teaching example to calculate regional and technical coefficients for the same engineering input into steel. Then return to Hewings’s five-industry account. Explain fixed proportions, constant returns, stable sourcing, capacity and benchmark prices. Write the steel sales equation and then the system $x=Rx+f$. Distinguish the direct dollar of final steel sales from first-round orders to suppliers. Trace the indirect link to mining through electrical engineering. Sum the steel column of the published inverse and interpret the \$2.18 gross output response. Hewings, §3.3, pp. 21–24, figs. 3.3–3.5. Reader p. 4.

### 6. Earnings, employment and household closure · slides 42–46

Apply sector-specific wage and job coefficients to industry output. Find households in the existing final-demand column and explain what becomes endogenous when households spend their additional earnings. Isolate induced industry output from the difference between the open and closed industry totals. Distinguish output per dollar of final sales from the Type I and Type II income multipliers per dollar of direct wages. Hewings, §3.4, pp. 24–27, figs. 3.6–3.9, and fig. 4.2, p. 29. Reader p. 5.

### 7. Empirical application and the CGE bridge · slides 47–54

First work through Hewings’s defense-to-nondefense spending shift (§4.1, pp. 28–30). Then aggregate Vietnam’s national SAM into seven teaching sectors and pool its ten household groups. Compute 0.618 VND of agricultural input purchases from all origins per VND of food-sector output. Compare with 0.533 for estimated domestic producer requirements. Run the demand shock in R, compare the two household closures and vary one sourcing assumption. [IFPRI dataset](https://doi.org/10.7910/DVN/9EHOYK) · [Data paper](https://hdl.handle.net/10568/176250)

Connect competition for labor and household purchasing power to [Module 7](../07-cge/README.md). The transportation practice uses Hewings’s coefficients and output multiplier. In the final Excel exercise, students locate construction’s input purchases, labor payments and household final demand in Vietnam’s seven-sector SAM. They choose the accounts for their technical coefficient formulas and explain what the SAM can tell them about the origins of construction inputs. Reader pp. 5–7.

**Problem set preparation.** Slides 25–26, 35, 53 and 54 give students practice reading a table and calculating regional requirements. Slides 48–51 and the R exercise prepare them to solve a demand shock, check the balance and interpret a sourcing change. Both PS 3 prompts are placeholders, so question-level alignment is pending.
