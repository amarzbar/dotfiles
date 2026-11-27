-- Ghost-text code completion from the Ollama server on mavis (over Tailscale).
--
-- Model: `mellum-fim`, a copy of mellum-32k (JetBrains Mellum 2.1) with a bare
-- `{{ .Prompt }}` template. It is sent a raw fill-in-the-middle prompt through
-- /api/generate with raw = true. Without raw, Ollama makes the model "think"
-- and you get a <think> essay instead of code.
--
-- Insert-mode keys (Option works as Alt in Ghostty):
--   <A-a> accept all   <A-l> accept line   <A-w> accept word
--   <A-]> next / ask now   <A-[> previous   <A-e> dismiss
-- :Minuet virtualtext toggle   turns auto-suggest on or off for this session.
--
-- The first suggestion after mavis has been idle can fail. Loading the model
-- takes about 40 s, longer than request_timeout. Once it is loaded, a
-- suggestion takes about 1 s, and the model stays loaded for an hour.

local OLLAMA = "http://mavis:11435"

-- The first non-blank line after the cursor's line, with its newline and
-- indentation. The model often writes past the gap and repeats the code
-- below the cursor, so generation stops when that line shows up.
local function suffix_stop(suffix)
  for line in (suffix or ""):gsub("^[^\n]*", "", 1):gmatch("\n([^\n]*)") do
    if line:match("%S") then
      return "\n" .. line
    end
  end
end

-- Auto-suggest stays off in the DSA practice repo, so it doesn't write the
-- solutions for you. <A-]> still asks for a suggestion there.
local function auto_suggest_allowed()
  return not vim.api.nvim_buf_get_name(0):find("/Coding/code-practice/", 1, true)
end

return {
  "milanglacier/minuet-ai.nvim",
  event = "InsertEnter",
  dependencies = { "nvim-lua/plenary.nvim" },
  opts = {
    provider = "openai_fim_compatible",
    n_completions = 1,
    context_window = 12000, -- characters around the cursor, well inside num_ctx 8192
    request_timeout = 4,
    throttle = 800,
    debounce = 300,
    after_cursor_filter_length = 15,
    enable_predicates = { auto_suggest_allowed },
    provider_options = {
      openai_fim_compatible = {
        name = "mavis",
        model = "mellum-fim",
        end_point = OLLAMA .. "/api/generate",
        api_key = "TERM", -- Ollama needs no key; minuet only checks that this env var exists
        stream = false,
        template = {
          prompt = function(before) return before end,
          suffix = function(_, after) return after end,
        },
        -- Turn minuet's OpenAI-style request into a raw Ollama request.
        transform = {
          function(req)
            local b = req.body
            local stop = { "<|endoftext|>", "<file_sep>", "<fim_prefix>", "<fim_suffix>", "<fim_middle>", "\n\n\n" }
            stop[#stop + 1] = suffix_stop(b.suffix)
            req.end_point = OLLAMA .. "/api/generate"
            req.body = {
              model = b.model,
              raw = true,
              stream = false,
              keep_alive = "1h",
              prompt = ("<filename>%s\n<fim_suffix>%s<fim_prefix>%s<fim_middle>"):format(
                vim.fn.expand("%:."),
                b.suffix or "",
                b.prompt or ""
              ),
              options = { num_predict = 128, temperature = 0.2, stop = stop },
            }
            return req
          end,
        },
        get_text_fn = {
          no_stream = function(json) return json.response end,
        },
      },
    },
    virtualtext = {
      auto_trigger_ft = { "*" },
      auto_trigger_ignore_ft = { "TelescopePrompt", "snacks_picker_input", "markdown", "text", "gitcommit" },
      keymap = {
        accept = "<A-a>",
        accept_line = "<A-l>",
        accept_word = "<A-w>",
        next = "<A-]>",
        prev = "<A-[>",
        dismiss = "<A-e>",
      },
      show_on_completion_menu = false,
    },
  },
}
