---
name: simplify
description: Rewrite text in a simplified technical English style. Run only when the user types /simplify.
disable-model-invocation: true
---

# Simplify

Rewrite the target text with the writing rules below.

## Target

- If the user gives text, a file, or an artifact after the command, rewrite that.
- If the user gives nothing, rewrite your previous response.
- If the target is a file, edit the file in place. Keep its structure, front matter, code blocks, and links.
- Do not change code, commands, paths, identifiers, or quoted output.
- Keep the meaning. Do not add or remove facts.

## Writing rules

Write about 80% of the way to ASD-STE100 (Simplified Technical English). Follow the rules below, but do not let strict compliance make the text awkward.

- Write one instruction or one fact per sentence.
- Keep procedural sentences to 20 words or fewer. Keep descriptive sentences to 25 words or fewer.
- Use active voice. Use the imperative for steps. Use passive voice only when it is necessary.
- Use the same word for the same thing. Do not use synonyms.
- Use noun clusters of 3 words or fewer.
- Write 6 sentences or fewer per paragraph. Give each paragraph one topic.
- Put a warning before the action it applies to.
- Use approved, plain words. If you must use a technical term, define it once. Then use only that term.
- Replace these words:

| Do not use | Use |
| --- | --- |
| utilize | use |
| ensure | make sure |
| prior to | before |
| in order to | to |
| commence | start |
| approximately | about |

## Output

- For text or a previous response, reply with only the rewritten text.
- For a file, edit the file. Then give a one-line summary of the change.
