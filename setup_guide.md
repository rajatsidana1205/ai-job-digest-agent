# Setup guide

How to run the agent with your own accounts. You need an n8n instance (cloud or self-hosted) and a Google account, plus free Supabase, Adzuna and Google AI Studio accounts.

> Never commit your keys. Export the workflow with placeholders in the `Workflow Configuration` node before sharing it.

## 1. Supabase: the agent's memory

1. Create a project and open **SQL Editor**.
2. Run [supabase_setup.sql](supabase_setup.sql).
3. Copy the project URL and the `service_role` key. In n8n, save them as a **Supabase API** credential.

## 2. Adzuna: the job listings

1. Register at [developer.adzuna.com](https://developer.adzuna.com).
2. Copy the Application ID and Application Key.

Check Adzuna's terms before any commercial use.

## 3. Master resume

1. Create a Google Doc with every real role, bullet, tool and achievement. It can be longer than two pages.
2. Copy the document ID: the part of the URL between `/d/` and `/edit`.

The AI can only use what is in this document, so keep it complete and true.

## 4. Google Gemini: the tailoring

1. Create an API key in [Google AI Studio](https://aistudio.google.com).
2. In n8n, save it as a **Google Gemini(PaLM) Api** credential.

The workflow is set to `models/gemini-3.8-flash`. If it returns a 404, that model has been retired: choose a current one in the `Google Gemini Chat Model` node.

Your resume is sent to Gemini. Check Google's data terms for the tier you use.

## 5. Google Drive and Gmail access

Self-hosted n8n needs its own Google OAuth app:

1. In [Google Cloud Console](https://console.cloud.google.com), create a project and enable the **Google Drive API** and **Gmail API**.
2. Set up the OAuth consent screen and add yourself as a test user. While the app is in "Testing", Google ends the sign-in every 7 days. Publishing the app avoids that.
3. Create a **Web application** client. Add n8n's callback URL under **Authorised redirect URIs**, not JavaScript origins.
4. In n8n, create a **Google Drive OAuth2** and a **Gmail OAuth2** credential with the client ID and secret, and sign in to each.

## 6. Import and configure the workflow

1. In n8n, create a workflow and choose **Import from File**, then pick [job_digest_agent_workflow.json](job_digest_agent_workflow.json).
2. Select your saved credential in every Supabase, Google Drive, Gmail and Gemini node.
3. Fill in the `Workflow Configuration` node:

| Field | What to enter | Default |
|---|---|---|
| `candidateName` | Your name, used in file names | `Your Name` |
| `resumeFileId` | The Google Doc ID from step 3 | placeholder |
| `jobSearchQueries` | Job searches, separated by commas | four data and AI roles |
| `jobLocation` | City to search around | `Melbourne` |
| `searchRadiusKm` | Search radius in km | `100` |
| `maxDaysOld` | How recent a listing must be, in days | `1` |
| `excludeTitleWords` | Skip titles containing these words | senior leadership and graduate programs |
| `adzunaAppId`, `adzunaAppKey` | From step 2 | placeholder |
| `userEmail` | Where to send the digest | placeholder |

The workflow runs at 12 pm Melbourne time. Change the time in `Daily Trigger` and the time zone in the workflow settings.

## 7. Test, then switch it on

1. Run the workflow once by hand. If there are no new jobs, set `maxDaysOld` to `7` for the test.
2. Check that the Google Docs, PDFs, database rows and email all arrive.
3. Read each resume against your master resume.
4. Publish the workflow so it runs every day.

If there are no new jobs on a given day, no email is sent.

## Common errors

| Error | Likely cause | Fix |
|---|---|---|
| Drive 404 "resource not found" | Full URL used instead of the document ID | Keep only the part between `/d/` and `/edit` |
| "Permission denied for table jobs" | Missing database grants | Run the `grant` lines in `supabase_setup.sql` |
| Supabase connection error | Free project paused after about a week without use | Restore it in the Supabase dashboard |
| Gemini 404 | The model has been retired | Pick a current model |
| "Invalid Origin" in Google Cloud | Callback URL is in the wrong field | Move it to Authorised redirect URIs |
| Old settings still used after a change | n8n reused earlier run data | Run `Workflow Configuration` again |
