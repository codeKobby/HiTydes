# Onboarding and authentication flow

## Entry and sequence

- The app's `/` entry route and initial location open the welcome screen.
- Welcome uses the supplied portrait "Achieve Your Goals Through Systems" illustration as its central artwork, without a separate product-name header or title.
- Supporting copy: "Build systems that turn your goals into lasting progress, adapting as life changes."
- New users continue through four basic questions, a first-goal introduction, optional goal setup, an editable review, and account creation.
- Welcome is the only first-run screen with a direct sign-in link for returning users.
- A verified new account receives volunteered answers and, when provided, the first goal. It then opens Home.

## Basic onboarding

The question sequence has no global Skip action. Answers are optional, including date of birth. Choosing an "Other" option reveals a description field; that field is required only while the option remains selected. There is no standalone free-text context question.

1. Date of birth, with a short explanation of why it may improve relevance.
2. Current situation, using selectable options such as employed, studying, self-employed, between jobs, caregiving, or other.
3. Responsibilities, such as work, school, family or care, home, community, or other.
4. Life interests, such as health, career, finances, relationships, or personal growth.

The fixed progress header uses a back action, an 8px progress bar, and a step count in one row. Its seven steps are the four questions, goal introduction, goal setup, and review. A user who defers goal setup proceeds directly to review.

## First goal and value preview

- The goal introduction explains that a rough idea is enough and offers "Start creating a goal" or "Do this later."
- Goal setup asks for one required outcome and an optional reason. Users can refine a vague goal later; this step does not ask for a target date, importance, or a fixed investigation questionnaire.
- The editable preview summarizes selected answers, descriptions for "Other," and the first goal when present. It does not describe the summary as an AI recommendation or a generated system.
- Goal and answer drafts remain in memory through account creation. A new account adds the goal once after authentication. Deferring leaves goal creation available later in Goals.

## Authentication pages

- Sign-up and sign-in each offer Apple, Google, and email/password.
- Provider buttons use the Apple and Google brand marks and the shared outlined-button styling.
- Auth titles and subtitles remain fixed while forms and notices scroll. The header has no elevation.
- Email sign-up leads to email confirmation with a 6-digit code.
- Password recovery leads through email entry, a 6-digit recovery code, and a new-password form.
- Successful new-account verification transfers volunteered answers and the optional goal once. Existing-user sign-in does not replace stored answers or add a goal.
- Protected app routes return unauthenticated users to onboarding. Authenticated users entering onboarding or auth routes go to Home.
- Welcome, onboarding, preview, and auth screens do not repeat the Hitydes wordmark in their headers.

## Current frontend boundary

The screens use an in-memory `AuthRepository` preview adapter. No email is sent and no Apple or Google provider is contacted until Supabase Auth is integrated. Drafts, preview sessions, saved answers, and goals remain memory-only and do not survive an app restart.
