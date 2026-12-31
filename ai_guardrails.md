# AI guardrails

A language model asked to improve a resume will make it more convincing, not more accurate. This page explains how the agent is kept honest. The full instructions are in [resume_prompt.txt](resume_prompt.txt).

## 1. Rules in the prompt

| Risk | Rule |
|---|---|
| Invented experience | Use only facts in the original resume. Never add tools, employers, certifications, metrics or achievements. |
| Bluffing on a gap | If the job asks for something the resume doesn't show, leave it out and don't imply it. |
| Inflated ownership | Keep the original level: "used" must not become "implemented", nor "supported" become "led". |
| Added outcomes | Don't add purposes, results or scope that the original doesn't state. |
| Changed facts | Keep employers, titles, dates and numbers exactly as written, including "(Internship)". |
| Wrong study status | A completed degree must never be described as in progress. |
| Edited references | Copy reference quotes word for word, with their attribution. |

The AI may rewrite the summary, reorder and rephrase bullets, and put relevant skills first.

## 2. Limits in the design

- **No apply step.** The workflow has no node that can submit an application. It only creates documents and emails its owner.
- **At most 5 resumes a day**, so each one can realistically be read.
- **Fixed output format.** The AI returns plain text under set headings, and code builds the document. The AI doesn't control the layout.
- **Low temperature (0.3)** for more consistent wording.
- **Visible source.** The email shows whether the AI saw the full job description or only a summary.

## 3. Human review

This is the guardrail that matters most. Prompt rules reduce errors but don't remove them. Before applying:

1. Open the Google Doc version.
2. Check every line against the master resume.
3. Edit anything that is unclear or overstated.
4. Decide whether the job is worth applying for.

## Known limits

- Nothing in the workflow automatically compares the tailored resume with the original. That check is done by a person.
- Some job pages block automated requests, so the AI sometimes works from a short summary.
- The resume and job description are sent to Google Gemini, so its data terms apply.
