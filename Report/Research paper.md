<img width="1200" height="600" alt="Before the Body Breaks_ Injury Risk" src="https://github.com/user-attachments/assets/5c6ab877-27ea-49d9-a9cf-25116ab7ef40" />

## How does Workload, Sleep and Fatigue Relate to Injury, and are those Relationships better Described by Straight Lines or by Thresholds?
### An SQL and C++ Study of 150 athletes across eight sports, each monitored for 24 weeks

**Natasha Gicheha** | Data Science and Analytics | December 2026

---

## Table of Contents

- [Abstract](#abstract)
- [1. Introduction](#1-introduction)
- [2. Why This Project Matters to Me](#2-why-this-project-matters-to-me)
- [3. Literature Review](#3-literature-review)
    - [3.1 Workload and injury](#31-workload-and-injury)
    - [3.2 Sleep](#32-sleep)
    - [3.3 Fatigue and subjective monitoring](#33-fatigue-and-subjective-monitoring)
    - [3.4 Injury as a multifactorial outcome](#34-injury-as-a-multifactorial-outcome)
- [4. A Real-World Natural Experiment: The Bundesliga Restart](#4-a-real-world-natural-experiment-the-bundesliga-restart)
- [5. Data and Methods](#5-data-and-methods)
    - [5.1 Dataset](#51-dataset)
    - [5.2 Engineered variables](#52-engineered-variables)
    - [5.3 SQL analysis](#53-sql-analysis)
    - [5.4 C++ analysis](#54-c-analysis)
    - [5.5 Cross-checking and ethics](#55-cross-checking-and-ethics)
- [6. Results](#6-results)
    - [6.1 Descriptive statistics](#61-descriptive-statistics)
    - [6.2 Correlations with injury](#62-correlations-with-injury)
    - [6.3 Injury rates by category](#63-injury-rates-by-category)
    - [6.4 Injured versus non-injured weeks](#64-injured-versus-non-injured-weeks)
    - [6.5 Sport, individuals and time](#65-sport-individuals-and-time)
- [7. Discussion](#7-discussion)
    - [7.1 Why modest correlations hide sharp risks](#71-why-modest-correlations-hide-sharp-risks)
    - [7.2 Consistency with published work and its limits](#72-consistency-with-published-work-and-its-limits)
    - [7.3 The Bundesliga lesson applied to my own choices](#73-the-bundesliga-lesson-applied-to-my-own-choices)
    - [7.4 Stacking and the case for a combined score](#74-stacking-and-the-case-for-a-combined-score)
    - [7.5 SQL and C++ as complementary tools](#75-sql-and-c-as-complementary-tools)
    - [7.6 What this means for a beginner in the gym](#76-what-this-means-for-a-beginner-in-the-gym)
- [8. Limitations](#8-limitations)
- [9. Conclusion](#9-conclusion)
- [References](#references)

---

## Abstract

Athlete injuries are often described as bad luck yet the monitoring data suggests injury risk builds in patterns. This project examines how training load, sleep and fatigue relate to injury using a synthetic longitudinal dataset of 150 athletes across eight sports, each monitored for 24 weeks (3,600 athlete-weeks). SQL is used to compare injury rates across risk categories. C++ is used to compute descriptive statistics, Pearson correlations and a weighted risk-score framework. Correlations with injury were modest (fatigue r = 0.32, training load r = 0.27, sleep r = −0.18), yet the category analysis revealed sharp thresholds. Injury occurred in about 26% of high-fatigue weeks versus 1.8% of low-fatigue weeks, in 23% of high-load weeks versus roughly 5% otherwise, and in 22% of weeks with under six hours of sleep versus about 7% with six or more. Age, experience and sport showed little correlation with injury. I argue that threshold behaviour explains why linear correlations understate practical risk, connect the result to conflicting published studies of the Bundesliga’s return from the 2020 COVID-19 lockdown and reflect on how my first seven weeks of deliberate training shaped the research question. Since the datasets used are synthetic, the findings demonstrate a method rather than establishing physiological fact.

**Keywords:** injury risk, athlete monitoring, training load, sleep, fatigue, SQL, C++, sports analytics

[↑ Back to contents](#table-of-contents)

---

## 1. Introduction

Every athlete who has lost a season to injury has asked what changed. The honest answer is nothing dramatic did. A few hard weeks, a few short nights and a growing tiredness accumulate until a muscle, tendon or joint gives way. Modern sport has responded by measuring almost everything: session intensity, hours trained, sleep, heart rate and subjective wellness. The promise of this monitoring is early warning. The difficulty is that more data does not automatically mean more insight and the field has a record of confident metrics that later drew serious criticism (Impellizzeri et al., 2020a; Zouhal et al., 2021).

**This paper asks a focused question: How does Workload, Sleep and Fatigue Relate to Injury, and are those Relationships better Described by Straight Lines or by Thresholds?** I analysed a synthetic dataset of 150 athletes tracked for 24 weeks in two complementary ways. SQL supported question-driven exploration, grouping weeks into low, moderate and high categories and comparing injury rates. C++ supported descriptive statistics, Pearson correlation and the design of a weighted risk score. Using both was deliberate: it allowed results to be cross-checked and showed what each tool does best.

The paper makes three contributions. First, it documents a transparent, reproducible pipeline for athlete monitoring data. Second, it shows that modest correlations can hide sharp practical thresholds. Third, it links these results to a real-world natural experiment, the return of professional football after the 2020 lockdown, where published studies of the same event reached different conclusions. Section 2 explains my motivation, Section 3 reviews the literature and Section 4 examines the Bundesliga case. Sections 5 and 6 present the methods and results, and Sections 7 to 9 discuss, qualify and conclude.

[↑ Back to contents](#table-of-contents)

---

## 2. Why This Project Matters to Me

Research is more honest when authors say where they stand, so I will. I have been going to the gym consistently for seven weeks, three times a week. I became more intentional about my physical health: not just planning, comparing or hating my body, but actually doing something about it. I am not an athlete in any professional sense. I am a beginner. But a beginner meets the central problem of this paper in miniature every day. Should I add weight or repeat last week’s load? Is the heaviness in my legs normal soreness or a warning? Does a night of five hours of sleep change what I should do in the session?

These are small versions of the questions sports scientists ask about elite athletes, and I noticed that my own answers were mostly guesses dressed up as discipline. As someone who works with data, I wanted to know whether those guesses could be replaced by evidence. The three variables in this study are not abstract to me. Training load is the weight I add to my leg press. Sleep is what I trade away in busy weeks, such as after a long leg workout and a term paper to finish. Fatigue is what I feel going up the stairs the day after leg day.

This closeness has benefits and costs. It gives me motivation and a practitioner’s sense of which questions matter, but it risks tempting me to read my own experience into the numbers. I therefore treat the analysis as a method demonstration on synthetic data and try to let the data, not my intuitions, set the conclusions. What I have already learned is that the pull to do more is real, and the scientific question is when more stops helping. This paper is my attempt to examine that question rigorously.

[↑ Back to contents](#table-of-contents)

---

## 3. Literature Review

### 3.1 Workload and injury

Quantifying training load starts with a simple idea: effort has two dimensions, how long and how hard. Foster et al. (2001) formalised this with the session rating of perceived exertion (session-RPE), multiplying perceived intensity by session duration. The load measure in this study follows the same logic, multiplying weekly training hours by RPE. Impellizzeri et al. (2019) note that such measures capture internal load, the athlete’s response, and should not be confused with external load such as distance covered or weight lifted.

The most influential use of load in injury prediction is the Acute Chronic Workload Ratio (ACWR), which compares recent load with the load an athlete is accustomed to. Gabbett (2016) described a training–injury prevention paradox: well-conditioned athletes with high chronic loads can tolerate demanding training, whereas sudden spikes are dangerous. Hulin et al. (2016) found in elite rugby league that high ratios were associated with injury while high chronic load appeared protective and Windt and Gabbett (2017) proposed a workload–injury aetiology model linking load to injury through athlete tolerance.

The ACWR has since drawn vigorous criticism. Impellizzeri et al. (2020a) argue that ratios carry statistical problems and that using them to recommend training changes presumes a causal effect that has not been shown. A companion paper catalogues conceptual and methodological pitfalls in training load–injury research (Impellizzeri et al., 2020b) and a further study questions the role of chronic load inside the ratio (Impellizzeri et al., 2021). Zouhal et al. (2021) summarise the field as controversial and in need of further evidence. From this I have learnt how exposure variables are constructed and categorised matters enormously.

### 3.2 Sleep

Sleep is a plausible modifiable risk factor causing injuries among athletes. In a survey of 112 adolescent athletes, Milewski et al. (2014) found that those sleeping fewer than eight hours on average were about 1.7 times likely to be injured as those sleeping eight or more. Sleep was among the strongest independent predictors leading to injury alongside school grade. von Rosen et al. (2017) reported that too little sleep, together with an unhealthy diet, was associated with a higher risk of new injury in adolescent elite athletes. Both studies involve adolescents and largely self-reported data, so generalising to adults requires caution.

### 3.3 Fatigue and subjective monitoring

In a systematic review, Saw et al. (2016) concluded that self-reported measures reflect the training response more sensitively and consistently than many commonly used objective markers. This supports including a subjective fatigue score alongside physiological measures. The consensus statement by Bourdon et al. (2017) likewise emphasizes combining several monitoring measures rather than relying on one.

### 3.4 Injury as a multifactorial outcome

Meeuwisse (1994) proposed a multifactorial model in which intrinsic susceptibility, exposure and an inciting event interact. Bahr and Holme (2003) argued that risk-factor research needs careful methodology, including clear definitions and prospective designs. Bittencourt et al. (2016) went further, suggesting that injury is the output of a complex system in which patterns of interacting factors matter more than any single predictor. This view motivates my combination of several variables and my interest in thresholds rather than isolated linear effects.

[↑ Back to contents](#table-of-contents)

---

## 4. A Real-World Natural Experiment: The Bundesliga Restart

In March 2020 the COVID-19 pandemic suspended professional football. The German Bundesliga played its last pre-lockdown match on 11 March and resumed 66 days later, on 16–17 May, finishing the season within 42 days (Krutsch et al., 2022). Players had lost normal access to team training, and nine match days were squeezed into six weeks. Many sports medicine practitioners doubted that such a restart could be done safely, and the league raised the number of permitted substitutions from three to five to limit physical strain (Seshadri et al., 2021). The restart was a rare natural experiment in workload: a sudden drop in exposure followed by a sudden spike.

The two published analyses I reviewed reached strikingly different conclusions. Seshadri et al. (2021), using publicly reported injuries for 537 players, compared the post-restart injury rate per game with a rate of 0.27 injuries per game established earlier in the season. They reported a rate more than three times higher after the restart, although the odds of an individual player being injured were not significantly raised (odds ratio 1.13, 95% CI 0.78–1.64). Krutsch et al. (2022), using a national injury registry and exposure-based rates, found that incidence over the nine post-restart match days (4.9 injuries per 1,000 hours of football) was not higher than in comparison periods and was lower than at the end of the previous season (6.9 per 1,000 hours). They suggested that the enforced rest may even have aided recovery.

Why the disagreement? The studies defined injury differently, drew on different data sources (public player reports versus a media-based registry standardised to consensus methods) and measured risk with different denominators (injuries per game versus incidence per 1,000 hours of exposure). Neither is simply wrong; each answers a slightly different question. For my purposes this is a powerful lesson. The conclusion about workload and injury depended on how risk was defined and counted, which is exactly the issue I face when I decide that a training load above 80 is “high”. It also shows why workload cannot be judged in isolation: the same schedule can mean different things depending on athletes’ preparation, recovery and the way risk is measured.

[↑ Back to contents](#table-of-contents)

---

## 5. Data and Methods

### 5.1 Dataset

All data are synthetic and describe no real individuals. The athlete table holds 150 athletes with ID, country, sport, gender, age, height, weight and years of experience, spread across eight sports (athletics, basketball, boxing, cycling, football, rugby, swimming and volleyball). The monitoring table holds one record per athlete per week for 24 weeks, giving 3,600 observations. Each record contains training hours (4–18), RPE (3–10), average sleep hours (4–10), a fatigue score (1–10), resting heart rate (45–75 bpm) and a binary injury flag. The overall weekly injury rate is 11.94%.

### 5.2 Engineered variables

Training load is training hours multiplied by RPE, following the session-RPE logic of Foster et al. (2001). Two further features were engineered in C++: a sleep deficit (the shortfall of sleep against a recommended baseline) and a recovery index combining sleep, fatigue and resting heart rate.

### 5.3 SQL analysis

Queries were written in MySQL and organised into twelve sections, each tied to a research question. Weeks were bucketed with CASE expressions: training load as low (below 50), moderate (50 to 80) or high (above 80); sleep as under 6, 6 to 8 or over 8 hours; and fatigue as low (1–3), moderate (4–6) or high (7–10). Injury rate in each bucket is the mean of the binary flag multiplied by 100. Joins to the athlete table supported comparisons by sport, age and experience, and grouped queries ranked athletes by average load, fatigue, sleep and injury count. These cut-offs were chosen by judgement, so I treat the category results as exploratory.

### 5.4 C++ analysis

A seven-module C++17 program loads both files, computes descriptive statistics (mean, median, range, variance and standard deviation), engineers features and calculates Pearson correlations between each risk factor and injury. It also specifies a weighted risk score from 0 to 100: training load (40%), fatigue (30%), sleep deficit (20%) and injury history (10%), with low (0–39), medium (40–69) and high (70–100) categories. At the time of writing, the athlete ranking produced by this score was still in development, so I do not report it.

### 5.5 Cross-checking and ethics

Where SQL and C++ compute the same quantity, results were compared. Mean training load (71.52), sleep (6.97), fatigue (5.22) and resting heart rate (60.18) matched exactly. Because the data are synthetic, no ethical approval or consent issues arise, but I stress that synthetic data cannot validate physiological claims.

[↑ Back to contents](#table-of-contents)

---

## 6. Results

### 6.1 Descriptive statistics

**Table 1.** *Descriptive statistics (C++)*

| Variable | Mean | Median | Min | Max | SD |
|---|---|---|---|---|---|
| Training load | 71.52 | 65.00 | 12 | 180 | 37.37 |
| Sleep (hours) | 6.97 | 7.00 | 4 | 10 | 1.74 |
| Fatigue score | 5.22 | 5.00 | 1 | 10 | 2.77 |
| Resting heart rate | 60.18 | 60.00 | 45 | 75 | 8.99 |

Training load is right-skewed: its mean exceeds its median and its standard deviation is about half the mean, so a minority of very heavy weeks stretches the distribution.

### 6.2 Correlations with injury

**Table 2.** *Correlations with the weekly injury flag*

| Factor | Pearson’s r | Shared variance (r²) |
|---|---|---|
| Fatigue score | 0.3246 | about 10.5% |
| Training load | 0.2686 | about 7.2% |
| Sleep duration | −0.1795 | about 3.2% |

All three relationships point in the expected direction, but none is strong. Even fatigue, the best single correlate, shares only about a tenth of its variance with injury.

### 6.3 Injury rates by category

**Table 3.** *Weekly injury rate by risk category (SQL)*

| Factor | Category | Weeks | Injury rate |
|---|---|---|---|
| Training load | Low (below 50) | 1,269 | 5.36% |
| Training load | Moderate (50–80) | 1,024 | 5.66% |
| Training load | High (above 80) | 1,307 | **23.26%** |
| Sleep | Under 6 hours | 1,194 | **21.69%** |
| Sleep | 6–8 hours | 1,233 | 6.89% |
| Sleep | Over 8 hours | 1,173 | 7.33% |
| Fatigue | Low (1–3) | 1,110 | 1.80% |
| Fatigue | Moderate (4–6) | 1,307 | 7.80% |
| Fatigue | High (7–10) | 1,183 | **26.04%** |

The pattern is not a smooth slope. Load shows almost no difference between low and moderate weeks and then a fourfold jump. Sleep shows a penalty below six hours but no further benefit above it. Fatigue is the exception, rising at each step, yet its top category carries roughly fourteen times the injury rate of its bottom category.

### 6.4 Injured versus non-injured weeks

**Table 4.** *Mean values in non-injured and injured weeks*

| Measure | Non-injured | Injured |
|---|---|---|
| Average training load | 67.82 | 98.78 |
| Average sleep (hours) | 7.08 | 6.12 |
| Average fatigue score | 4.89 | 7.66 |
| Average age (years) | 27.01 | 27.18 |
| Average experience (years) | 6.34 | 6.66 |

Injured weeks carried far higher load and fatigue and less sleep, whereas age and experience barely differed.

### 6.5 Sport, individuals and time

Injury rates by sport ranged from 15.69% in athletics to 10.00% in swimming, with boxing (12.86%), basketball (12.50%), football and rugby (11.46% each), cycling (10.98%) and volleyball (10.68%) between them. With roughly 19 athletes per sport on average, these differences are modest. Ranking individual athletes on four separate lists (highest average load, highest average fatigue, most injuries and lowest average sleep) identified one athlete, ID 60, who appeared on all four. Weekly injury rates fluctuated between about 8% and 19%, peaking at 19.33% in week 21, with no sustained upward or downward trend.

[↑ Back to contents](#table-of-contents)

---

## 7. Discussion

### 7.1 Why modest correlations hide sharp risks

The central finding is a mismatch between two views of the same data. Correlation says that fatigue, load and sleep are only weakly related to injury. The category analysis says that certain weeks are several times riskier than others. Both are true. Pearson’s r measures how well a straight line summarises a relationship. If risk stays low across most of the range and then jumps, a line fits poorly even though the practical consequences of crossing the threshold are large. For a coach, the second view is more useful: the question is not how much risk rises per unit of fatigue, but when an athlete has entered the danger zone.

This matters for the wider literature. If risk behaves like a threshold, then analyses that rely on linear terms or on arbitrary categories may either miss effects or manufacture them, which is part of what critics of ratio-based metrics worry about (Impellizzeri et al., 2020a, 2020b). It also fits the complex-systems view that injury emerges from interacting factors rather than a single cause (Bittencourt et al., 2016).

### 7.2 Consistency with published work and its limits

The direction of my sleep result agrees with Milewski et al. (2014) and von Rosen et al. (2017): less sleep goes with more injury. The threshold differs, with six hours here against eight in the adolescent studies. This is unsurprising, because my data are synthetic, describe adults and use a different outcome definition. The slight uptick above eight hours (7.33% versus 6.89%) is small enough to be noise, and I do not interpret it. The strong role of subjective fatigue also echoes Saw et al. (2016), who found self-reported measures to be sensitive indicators of training response. A reasonable reading is that how an athlete feels carries information that objective load numbers alone may miss.

### 7.3 The Bundesliga lesson applied to my own choices

The Bundesliga studies showed that identical events can yield opposite conclusions when injury and exposure are defined differently. My SQL thresholds are subject to the same problem. Had I defined high load as above 90 or high fatigue as 8 and above, the exact percentages would change. What I would expect to survive is the shape of the result, a low plateau followed by a sharp rise, but that is a hypothesis for future testing, not something I have shown. The honest conclusion is that definitions should be stated, justified and varied in sensitivity analyses.

### 7.4 Stacking and the case for a combined score

The appearance of athlete 60 on all four watch-lists illustrates why single-variable ranking is limited. This athlete combines heavy load, high fatigue, short sleep and repeated injury. Rankings on separate variables cannot show how these factors combine, which is the rationale for the weighted score in the C++ module. The score’s weights are currently assumptions. A natural next step is to estimate them from data, for example with logistic regression, and to compare the learned weights with my expert-style 40/30/20/10 split.

### 7.5 SQL and C++ as complementary tools

The two tools performed different jobs well. SQL made category comparison, grouping, joining and ranking short and readable, with each query close to the plain-English question. C++ was the natural home for custom statistics such as variance and Pearson correlation, and for scoring logic that benefits from functions and explicit control. Their exact agreement on shared metrics increases my confidence that the pipeline is correct. In my experience here, SQL for finding where the signal is and C++ for quantifying and combining it is a productive division of labour.

### 7.6 What this means for a beginner in the gym

I am cautious about turning synthetic findings into personal rules. But the framework changes how I think. It suggests treating persistent fatigue as a signal rather than a nuisance, watching for short sleep before hard sessions, and judging a week by its combination of load, sleep and fatigue rather than by effort alone. Those are hypotheses about my own habits, consistent with the literature but not proven by this study.

[↑ Back to contents](#table-of-contents)

---

## 8. Limitations

Several limitations qualify these results. First, and most important, the data are synthetic. The thresholds I observed may largely reflect how the data were generated, so the results demonstrate that the pipeline can recover structured relationships, not that real athletes behave this way.

Second, the analysis is associational. Load, sleep and fatigue are measured in the same week as the injury flag, so temporal order is unclear: an injury could raise reported fatigue or reduce sleep rather than follow from them. Lagged predictors, such as the previous week’s fatigue, would address this.

Third, the category cut-offs are arbitrary, and the three factors are correlated with one another, so univariate comparisons overlap and cannot separate individual contributions. Fourth, subgroup and weekly samples are small, so sport-level and week-level differences are unstable. Fifth, injury is a binary flag with no severity, type or mechanism, and the dataset has no external load measures.

Finally, the weighted risk score is unvalidated, and its athlete ranking was not complete at the time of writing. The SQL watch-lists also identify athletes only by ID.

[↑ Back to contents](#table-of-contents)

---

## 9. Conclusion

This study set out to ask when training stops building an athlete and starts breaking one. In a synthetic dataset of 3,600 athlete-weeks, fatigue, training load and sleep were each modestly correlated with injury, yet the weeks beyond certain thresholds were several times riskier than the rest. High fatigue, high load and under six hours of sleep stood out, while age, experience and sport mattered little. The apparent contradiction between modest correlations and large category effects is resolved by recognising that risk may behave like a threshold, which a linear coefficient summarises poorly.

The Bundesliga restart gave this a real-world frame. Two careful studies of the same event disagreed because they defined and counted injury differently, a reminder that conclusions in this field depend on method as much as on data. Running the same questions in SQL and C++ gave me a way to cross-check results and to understand the strengths of each tool.

Future work should test lagged and rolling workload features, including the acute:chronic ratio with attention to its criticisms. It should also fit multivariable models such as logistic regression, run sensitivity analyses on every cut-off and validate the approach on real monitoring data. On a personal level, this project began as a beginner’s curiosity about how hard to push. It has left me with a more disciplined version of the same curiosity: look for the threshold, respect recovery and be honest about what the data can and cannot say.

[↑ Back to contents](#table-of-contents)

---

## References

Bahr, R., & Holme, I. (2003). Risk factors for sports injuries: A methodological approach. *British Journal of Sports Medicine, 37*(5), 384–392.

Bittencourt, N. F. N., Meeuwisse, W. H., Mendonça, L. D., Nettel-Aguirre, A., Ocarino, J. M., & Fonseca, S. T. (2016). Complex systems approach for sports injuries: Moving from risk factor identification to injury pattern recognition. *British Journal of Sports Medicine, 50*(21), 1309–1314.

Bourdon, P. C., Cardinale, M., Murray, A., Gastin, P., Kellmann, M., Varley, M. C., … Cable, N. T. (2017). Monitoring athlete training loads: Consensus statement. *International Journal of Sports Physiology and Performance, 12*(Suppl. 2), S2-161–S2-170.

Foster, C., Florhaug, J. A., Franklin, J., Gottschall, L., Hrovatin, L. A., Parker, S., Doleshal, P., & Dodge, C. (2001). A new approach to monitoring exercise training. *Journal of Strength and Conditioning Research, 15*(1), 109–115.

Gabbett, T. J. (2016). The training–injury prevention paradox: Should athletes be training smarter and harder? *British Journal of Sports Medicine, 50*(5), 273–280.

Hulin, B. T., Gabbett, T. J., Lawson, D. W., Caputi, P., & Sampson, J. A. (2016). The acute:chronic workload ratio predicts injury: High chronic workload may decrease injury risk in elite rugby league players. *British Journal of Sports Medicine, 50*(4), 231–236.

Impellizzeri, F. M., Marcora, S. M., & Coutts, A. J. (2019). Internal and external training load: 15 years on. *International Journal of Sports Physiology and Performance, 14*(2), 270–273.

Impellizzeri, F. M., McCall, A., Ward, P., Bornn, L., & Coutts, A. J. (2020b). Training load and its role in injury prevention, part 2: Conceptual and methodologic pitfalls. *Journal of Athletic Training, 55*(9), 893–901. https://doi.org/10.4085/1062-6050-501-19

Impellizzeri, F. M., Tenan, M. S., Kempton, T., Novak, A., & Coutts, A. J. (2020a). Acute:chronic workload ratio: Conceptual issues and fundamental pitfalls. *International Journal of Sports Physiology and Performance, 15*(6), 907–913. https://doi.org/10.1123/ijspp.2019-0864

Impellizzeri, F. M., Woodcock, S., Coutts, A. J., Fanchini, M., McCall, A., & Vigotsky, A. D. (2021). What role do chronic workloads play in the acute to chronic workload ratio? Time to dismiss ACWR and its underlying theory. *Sports Medicine, 51*(3), 581–592. https://doi.org/10.1007/s40279-020-01378-6

Krutsch, W., Hadji, A., Tröß, T., Szymski, D., aus der Fünten, K., Gärtner, B., Alt, V., & Meyer, T. (2022). No increased injury incidence in the German Bundesliga after the SARS-CoV-2 virus lockdown. *Archives of Orthopaedic and Trauma Surgery, 142*, 1571–1578. https://doi.org/10.1007/s00402-021-04060-2

Meeuwisse, W. H. (1994). Assessing causation in sport injury: A multifactorial model. *Clinical Journal of Sport Medicine, 4*(3), 166–170.

Milewski, M. D., Skaggs, D. L., Bishop, G. A., Pace, J. L., Ibrahim, D. A., Wren, T. A. L., & Barzdukas, A. (2014). Chronic lack of sleep is associated with increased sports injuries in adolescent athletes. *Journal of Pediatric Orthopaedics, 34*(2), 129–133. https://doi.org/10.1097/BPO.0000000000000151

Saw, A. E., Main, L. C., & Gastin, P. B. (2016). Monitoring the athlete training response: Subjective self-reported measures trump commonly used objective measures: A systematic review. *British Journal of Sports Medicine, 50*(5), 281–291.

Seshadri, D. R., Thom, M. L., Harlow, E. R., Drummond, C. K., & Voos, J. E. (2021). Case report: Return to sport following the COVID-19 lockdown and its impact on injury rates in the German soccer league. *Frontiers in Sports and Active Living, 3*, Article 604226. https://doi.org/10.3389/fspor.2021.604226

von Rosen, P., Frohm, A., Kottorp, A., Fridén, C., & Heijne, A. (2017). Too little sleep and an unhealthy diet could increase the risk of sustaining a new injury in adolescent elite athletes. *Scandinavian Journal of Medicine & Science in Sports, 27*(11), 1364–1371.

Windt, J., & Gabbett, T. J. (2017). How do training and competition workloads relate to injury? The workload–injury aetiology model. *British Journal of Sports Medicine, 51*(5), 428–435.

Zouhal, H., Boullosa, D., Ramirez-Campillo, R., Ali, A., & Granacher, U. (2021). Editorial: Acute:chronic workload ratio: Is there scientific evidence? *Frontiers in Physiology, 12*, Article 669687. https://doi.org/10.3389/fphys.2021.669687

[↑ Back to contents](#table-of-contents)
