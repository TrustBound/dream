- add all files to the commit (i.e. `git add .`)
- create a proper conventional commit with the issue number as the scope, if we're on a branch with an issue number (i.e. feat(DRM-123): descriptive name of change)
- push the branch to the remote repository
- add all files to the commit (i.e. `git add .`)
- create a conventional commit message for the changes
- if the branch has an issue number, use the issue number (i.e. DRM-123) as the scope

The format of the conventional commit message should be:

Read https://www.conventionalcommits.org/en/v1.0.0/#specification carefully before creating the commit message.

```
{scope}: {descriptive name of change}

## Why This Change Was Made
- a full explanation of why the change was made so that a future engineer can understand the reasoning behind the change

## What Was Changed
- a technical explanation of what was changed

## Note to Future Engineer
- explain anything that is not obvious from the changes that may be a gotcha for future engineers
- add some coding humor for the future engineer. That engineer probably just went through some pain with this code, so the joke says "we get you, we were here too". It can be sarcastic about the code, the bug or the situation, but never about a person, a project or a tool. Never make the reader feel stupid
```