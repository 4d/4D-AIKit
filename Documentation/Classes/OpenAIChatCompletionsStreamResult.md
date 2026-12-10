# OpenAIChatCompletionsStreamResult

## Inherits

- [OpenAIStreamResult](OpenAIStreamResult.md): `data`, `success`, `terminated`, `usage` and `errors`

A chunk of a streamed chat completion, received by `onData`: its choices hold `delta` messages.

## Computed Properties

| Property   | Type                                   | Description                                                         |
|------------|----------------------------------------|---------------------------------------------------------------------|
| `choice`   | [OpenAIChoice](OpenAIChoice.md) | Returns a choice data, with a `delta` message.                             |
| `choices`  | Collection  | Returns a collection of [OpenAIChoice](OpenAIChoice.md) data, with `delta` messages.           |

### usage

The `usage` property returns an object containing token usage information, available only in the final streaming chunk when enabled via `stream_options.include_usage: True` in the request parameters.

The structure is the same as [OpenAIChatCompletionsResult](OpenAIChatCompletionsResult.md#usage):

| Field | Type | Description |
|-------|------|-------------|
| `prompt_tokens` | Integer | Number of tokens in the prompt. |
| `completion_tokens` | Integer | Number of tokens in the completion. |
| `total_tokens` | Integer | Total tokens used (prompt + completion). |
| `prompt_tokens_details` | Object | Breakdown of prompt tokens (optional). |
| `completion_tokens_details` | Object | Breakdown of completion tokens (optional). |

> **Note:** To receive usage information in streaming responses, you must set `stream_options: {include_usage: True}` in your request parameters. See [OpenAIChatCompletionsParameters](OpenAIChatCompletionsParameters.md) for details.
