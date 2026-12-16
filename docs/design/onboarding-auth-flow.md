# Onboarding and authentication flow

## Entry and sequence

- The app's `/` entry route and initial location open a welcome screen.
- Welcome uses the supplied portrait "Achieve Your Goals Through Systems" illustration as its central artwork, without a separate product-name header or title.
- The supporting copy reads: "Build systems that turn your goals into lasting progress, adapting as life changes."
- New users continue from welcome into basic onboarding, then review a value preview, then create an account.
- Welcome is the only first-run screen with a direct sign-in link for returning users.
- A verified new account receives the volunteered context and opens Home. Goal creation remains optional and separate.

## Basic onboarding

The welcome screen has one clear Continue action and a quiet, secondary sign-in link. The question sequence has no global Skip action; answers remain optional and users can continue without sharing personal details. The progress indicator includes the preview, so the first question begins at one of six steps rather than zero.

1. Date of birth, with a short explanation of why it may improve relevance.
2. Current situation, using selectable options such as employed, studying, self-employed, between jobs, caregiving, or other.
3. Responsibilities, such as work, school, family or care, home, community, or other.
4. Life interests, such as health, career, finances, relationships, or personal growth.
5. Optional free-text context, limited to 500 characters.

Do not ask about prior failures or investigate a goal in this flow. A person can move through the guided sequence without providing answers and still continue to the preview.

## Value preview

Show a deterministic summary of the user's answers and explain how Hitydes is designed to consider responsibilities, clarify desired changes, and adapt plans. Let the user edit answers. Do not describe this as an AI recommendation or a generated system.

## Authentication pages

- Sign-up and sign-in each offer Apple, Google, and email/password.
- Email sign-up leads to email confirmation with a 6-digit code.
- Password recovery leads through email entry, a 6-digit recovery code, and a new-password form.
- Successful new-account verification transfers the onboarding draft once as user-reported context. Existing-user sign-in does not replace stored context.
- Protected app routes return unauthenticated users to onboarding. Authenticated users entering onboarding or auth routes go to Home.
- Welcome, onboarding, preview, and auth screens do not repeat the Hitydes wordmark in their headers.

## Current frontend boundary

The screens use an in-memory `AuthRepository` preview adapter. No email is sent and no Apple or Google provider is contacted until Supabase Auth is integrated. Preview screens state this clearly. Drafts, preview sessions, and saved context are memory-only until persistent auth and account-context services are connected.
