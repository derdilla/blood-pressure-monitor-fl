# Code of conduct

As a basis for working together every community member, sponsor, or maintainer has to agree to following these following basic principles in all interaction related to this project or its users.

1. Respect each other as human beings
2. Don't participate in unrelated discussions like politics or personal differences
3. Follow all applying laws
4. Act in the best interest of the apps users
5. Follow our guidelines on LLM use

This code of conduct explicitly encourages taking controversial stands on technical topics, as these improve the resulting solutions.

Violating these basic rules, especially if done repeatedly or deliberately, _will_ result in exclusion from discussions and/or contributions.

Anyone can privately raise concerns by sending an email to [contact@derdilla.com](mailto://contact@derdilla.com).

## LLM use

When contributing, please be mindful of LLM (AI) use:
- Familiarize yourself with [ethical concerns](https://en.wikipedia.org/wiki/Large_language_model#Societal_concerns) around AI use.
- Don't use LLM output in communication (issues, comments, documentation).
    - You may use LLMs for _literal_ translations.
    - You may include raw LLMs output in a collapsed `<details>` element, if it is not necessary to understand the comment.
- Don't use LLMs to implement features or fix bugs.
    - You may try to use LLMs to understand the code-base.
    - You may use LLMs for testing and out-of-release debugging infrastructure.
    - You may use LLMs for prototyping or investigating how a bluetooth device works.
    - You may use LLMs in refactorings if they are clearly-cut and easy to verify. This will be decided on a case-by-case basis.
    - You may use LLMs for implementing architecturally contained features that are off the main path. E.g. supporting a new device, adding an unusual export format, implementing a new statistic.

It is your responsibility to make sure generated code works, is _simple_, _ideomatic_, and _bug-free_. AI-slop PRs that seem low-effort or need multiple rounds of review get thrown out.
