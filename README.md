# AI Job Digest Agent (n8n + Google Gemini)

An AI agent that finds new Australian job listings every day, tailors a master resume to each one under strict accuracy rules, and emails me a digest to review. **It never applies for a job. A person checks every resume and decides what to send.**

I built it because rewriting the same resume for every role takes hours. Most of that work is repetitive. The judgement isn't, so the agent does the first part and leaves the second to me.

> **No personal data or keys are in this repository.** API keys, account IDs and my own resume have been replaced with placeholders. The screenshots use a fictional candidate and invented employers.

---

## How it works

```mermaid
flowchart TD
    A(["Runs once a day in n8n"]) --> B["1. Find new listings (Adzuna API)"]
    B --> C["2. Filter out repeats (Supabase)"]
    C --> D["3. Read the full job description"]
    D --> E["4. Tailor the master resume (Google Gemini)"]
    E --> F["5. Produce a Google Doc and PDF"]
    F --> G["6. Deliver one digest email (Gmail)"]
    G --> H{{"7. A person reviews and decides"}}
```

| Step | What happens | Tool |
|---|---|---|
| 1. Find | Runs several role searches for new listings | Adzuna API |
| 2. Filter | Removes repeats, unsuitable titles and jobs already processed, then keeps the 5 newest | Supabase (PostgreSQL) |
| 3. Read | Fetches the full job description where it can, otherwise uses the listing's summary | HTTP |
| 4. Tailor | Adapts the master resume to the job, using only facts already in it | Google Gemini |
| 5. Produce | Creates an editable Google Doc and a PDF for each job | Google Drive API |
| 6. Deliver | Records the job and sends one email with every link | Supabase, Gmail |
| 7. Decide | A person checks each resume, edits it and applies | Human in the loop |

---

## What it produces

### 1. The digest email
![Digest email with five sample jobs](1_digest_email.png)

The "JD used" column shows whether the AI saw the full job description or only the short summary, so I know which resumes need a closer look.

### 2. A tailored resume
![Sample resume for a fictional candidate](2_tailored_resume.png)

---

## The guardrails

In early tests I read what the AI had actually written. Every change sounded better, and none of it was true:

| The resume said | The AI wrote |
|---|---|
| Completed degree | "In progress" |
| Used VBA | "Implemented VBA solutions" |
| No such result | Outcomes that never happened |

So I wrote the rules into the system:

- Use only facts from the original resume. No invented tools, metrics or results.
- If the job asks for something the resume doesn't show, leave it out.
- Don't upgrade the ownership in a verb ("used" must not become "implemented").
- Keep job titles, dates, numbers and reference quotes word for word.

Prompt rules reduce errors but don't remove them, which is why the human review step stays. More detail is in [AI guardrails](ai_guardrails.md), and the full prompt is in [resume_prompt.txt](resume_prompt.txt).

---

## Problems I hit and how I fixed them

| Problem | Fix |
|---|---|
| The job API rejected parallel calls | Searches run one at a time, with a pause between them |
| The AI model was overloaded at peak times | Automatic retries with a wait between attempts |
| A free LaTeX-to-PDF service timed out and hit its quota | Moved PDF creation into Google Docs, which also keeps the data private |
| The same job could come back with a different link | Jobs are matched on their Adzuna ID instead of the link |
| "Permission denied for table jobs" in Supabase | Added explicit grants to the setup script |
| The AI inflated resume details | Stricter rules on ownership, status and titles |

---

## Run it yourself

1. Create the database table with [supabase_setup.sql](supabase_setup.sql).
2. Import [job_digest_agent_workflow.json](job_digest_agent_workflow.json) into n8n.
3. Add your own credentials and fill in the `Workflow Configuration` node.
4. Run it once by hand, check the results, then publish it.

Full steps are in the [setup guide](setup_guide.md).

---

## Repository contents

| File | What it is |
|---|---|
| `job_digest_agent_workflow.json` | The n8n workflow (22 nodes), ready to import |
| `supabase_setup.sql` | Creates and secures the table that remembers processed jobs |
| `resume_prompt.txt` | The full instructions given to the AI |
| `setup_guide.md` · `ai_guardrails.md` | Documentation |
| `1_digest_email.png` · `2_tailored_resume.png` | Sample output |

## Tools
n8n · Google Gemini · Adzuna API · Supabase (PostgreSQL) · Google Drive API · Gmail API · JavaScript · SQL

## About
Built by **Rajat Sidana**, data and AI analyst in Melbourne.
[LinkedIn](https://www.linkedin.com/in/rajat-sidana-48063220b) · [Portfolio](https://rajat-sidana-portfolio.netlify.app)
