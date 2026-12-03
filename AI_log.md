# AI-use log

<!-- Sections marked TODO must be filled in by me (Sofi), not by the AI. -->

## 1. Tool, tier and date

- **Tool:** Claude (Anthropic), model Claude Opus 5.5, used in the Claude desktop app
- **Tier:** TODO (e.g. Free / Pro)
- **Dates:** 2–3 December 2026 (one conversation, about 21:43 on 2 Dec to the early hours of 3 Dec, Kyiv time)

## 2. My prompts, verbatim

The conversation was in Ukrainian. Prompts are copied exactly, including typos, with my English translation in brackets. Where I sent a screenshot or a file, this is noted in [square brackets].

**Note on timing:** I used the AI to understand the assignment and the GitHub steps *before* writing `MY_FORECAST.md` (prompts 1–13). In these prompts the AI explained the task, gave GitHub instructions, translated the three dimension names and gave neutral starter phrases ("I expect that…", "because…"). It did not write or suggest the content of my forecast, and it refused to translate my forecast text (prompt 6) because of the "before any AI tool" rule. The forecast content is my own.

1. *(I pasted the full assignment text from the course email, starting with "Tomorrow's practical (Thursday, 26 November) is dedicated to a new homework assignment…" and ending with "7, 11 and 14 December: group presentations of your final projects.", then added:)*
   > Це задання на предмет соціологія: [assignment text] Поясни спочатку що тут треба зробиит *(EN: First explain what needs to be done here.)*
2. > Я розумію, що я роблю тільки оцей нульовий і перший пункт сама, а далі вже з 2 по 6 ти. *(EN: I understand that I only do step zero and step one myself, and you do steps 2 to 6.)*
3. > Добре, тобто зараз я пишу тобі в чат 5-7 рядків, що, на мою думку, буде з вірою, належністю і практикою у 2036 році конкретної країни, яку я обрала, чи як? *(EN: OK, so now I write you 5–7 lines in the chat about what I think will happen to believing, belonging and practice in 2036 in the country I chose, is that right?)*
4. > [screenshot of my GitHub dashboard] Окей, я відкрила GitHub. І що мені робити далі? Що мені куди писати? *(EN: OK, I opened GitHub. What do I do next? What do I write where?)*
5. > [screenshot of my new repository, no text]
6. > Я можу тобі написати сюди в чат, ось ці речення українською, а ти переклади їх англійською. Так можна? *(EN: Can I write these sentences here in Ukrainian and you translate them into English? Is that allowed?)*
7. > Добре, напиши мені тоді ще раз, які прогнози мені треба написати. *(EN: OK, then tell me again which forecasts I need to write.)*
8. > То я таки не зрозуміла, мені треба вибрати якусь країну чи просто загалом про віру? Чи треба окремо про країну якусь писати? *(EN: I still don't get it: do I need to choose a country or write about belief in general? Do I need to write about a specific country?)*
9. > Так я дивлюсь, що в мене тут лише віра, належність і практика. То як мені написати 5-7 рядків, коли тут всього лиш 3? *(EN: I see I only have believing, belonging and practice. How do I write 5–7 lines when there are only 3?)*
10. > who will believe, who will belong, and who will practise? Можеш лише ось допомогти перекласти ось ці слова в іменники. Ну, щоб було один іменник. *(EN: Can you just help translate these words into nouns, one noun each?)*
11. > А як мені писати? Мені писати, що я думаю, що і так далі, чи мені писати прямо от, ніби як фактами. От там українці в такому-то році будуть такими-то, такими-то. *(EN: How should I write? Should I write "I think that…" etc., or write it as facts, like "Ukrainians in year X will be such and such"?)*
12. > Напиши мені, фрази, от на початок, да, тобто я очікую, що мені здається, що, на мою думку, там буде що там інше, щось таке, типу початкові фрази. *(EN: Give me starter phrases, like "I expect that", "it seems to me that", "in my opinion", something like that.)*
13. > Англійською *(EN: In English.)*
14. > [screenshot of MY_FORECAST.md in the GitHub editor] Я написала *(EN: I've written it.)*
15. > Я не бачу ссылки на це покликання. Дай мені ссылку на це покликання, яке ти ось знайшов, щоб я його закачав. *(EN: I don't see the link. Give me the link you found so I can download it.)*
16. > [screenshot of the GESIS EVS Trend File page; attached file F00011411-Trends_VS_1981_2022_rds_v4_1.zip] в 2 кроці не розумію що скачувати *(EN: in step 2 I don't understand what to download)*

TODO: add any further prompts sent after this point.

## 3. What the AI produced

- An explanation of the task and step-by-step GitHub instructions.
- Links to the data pages (WVS trend file, GESIS / IVS page).
- `analysis.R`. The AI chose the variables (F050, F025, F028), the cohort groups, the three forecast models (A cohort replacement, B cohort + trend, C aggregate trend), the bootstrap range and the back-cast design, then ran the script and produced the tables and charts in `results/`.
- It noticed that in the 2020 wave only 3% are coded "no denomination" while 21% are "don't know / no answer". It searched the web and found a Razumkov Centre figure (15% not belonging in 2020), then added an alternative coding and a combined belonging range.
- First drafts of `README.md` (results write-up), `SCENARIO.md` and this log (structure, prompt list and this section).

## 4. What I did with the output, and why

I used the AI to understand the assignment and how to use GitHub.
I kept the code, tables and charts that the AI made, because it demonstrates the whole research that I wanted to analyse. 
In SCENARIO.md I kept the AI draft, but I added my own paragraph where I wanted to add my own point of view about the research. 
I checked one claim from the AI myself (see section 5).

## 5. A claim checked against a named source

Suggested claim to check:

> **Claim (from the AI):** "In the WVS 2020 Ukraine data only 3% are coded as not belonging to any denomination, but the Razumkov Centre found about 15% not belonging to any religious group in 2020."

How to check: open the Razumkov Centre religion report (for example *Specifics of religious and church self-determination of citizens of Ukraine: trends 2000–2021*, razumkov.org.ua) and find the 2020 share of people who "do not belong to any religion". Compare it with the 2020 row in `results/table_by_wave.csv` (belonging 97.0%).

- **Source I used:** Razumkov Centre, "Specifics of religious and church self-determination of citizens of Ukraine: trends 2000–2021", https://razumkov.org.ua/uploads/article/2021_Religiya_eng.pdf, page 39–40
- **What the source says:** In 2020, 19% of Ukrainians did not belong to any religion.
- **Verdict (confirmed / partly / wrong):** confirmed 
