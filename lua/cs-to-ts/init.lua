-- ~/.config/nvim/lua/plugins/cs-to-ts.lua
-- Convert one or more C# classes in a file to TypeScript interfaces

local M = {}

local TYPE_MAP = {
  int = "number",
  long = "number",
  float = "number",
  double = "number",
  decimal = "number",
  bool = "boolean",
  char = "string",
  string = "string",
  Guid = "string",
  DateTime = "string",
  ["byte%[%]"] = "Uint8Array",
  object = "any",
  dynamic = "any",
}

-- Convert a single C# class block to a TypeScript interface
local function convert_single_class(block)
  local ts_lines = {}

  local class_name, base_class = block:match("class%s+([%w_<>]+)%s*:%s*([%w_<>]+)")
  if not class_name then
    class_name = block:match("class%s+([%w_<>]+)")
  end
  if not class_name then
    return nil
  end

  local header = "export interface " .. class_name
  if base_class then
    header = header .. " extends " .. base_class
  end
  table.insert(ts_lines, header .. " {")

  for line in block:gmatch("[^\r\n]+") do
    local cstype, name =
        line:match("^%s*[%w%s]+%s+([%w_%[%]?<>]+)%s+([%w_]+)%s*[%{;=]")

    if cstype and name then
      local optional = cstype:find("?") and "?" or ""
      cstype = cstype:gsub("%?", ""):gsub("%[%]", "[]")

      local tstype = TYPE_MAP[cstype]

      if not tstype then
        local key, val = cstype:match("Dictionary<([%w_]+),%s*([%w_]+)>")
        if key and val then
          local key_type = TYPE_MAP[key] or key
          local val_type = TYPE_MAP[val] or val
          tstype = "{ [key: " .. key_type .. "]: " .. val_type .. " }"
        else
          local inner = cstype:match("List<([%w_]+)>")
          if inner then
            tstype = (TYPE_MAP[inner] or inner) .. "[]"
          elseif cstype:match("%[%]") then
            local arr_type = cstype:match("([%w_]+)%[%]")
            tstype = (TYPE_MAP[arr_type] or arr_type) .. "[]"
          else
            tstype = TYPE_MAP[cstype] or cstype
          end
        end
      end

      local ts_name = name:match("^[A-Z][A-Z]") and name
          or (name:sub(1, 1):lower() .. name:sub(2))

      table.insert(ts_lines, string.format("  %s%s: %s;", ts_name, optional, tstype))
    end
  end

  table.insert(ts_lines, "}")
  return table.concat(ts_lines, "\n")
end

-- Extract and convert all C# class blocks in a file
function M.cs_to_ts_all(csharp)
  local class_blocks = {}
  local in_class, brace_level = false, 0
  local current_block = {}

  for line in csharp:gmatch("[^\r\n]+") do
    if line:match("^%s*public%s+class%s+") then
      if in_class and #current_block > 0 then
        table.insert(class_blocks, table.concat(current_block, "\n"))
        current_block = {}
      end
      in_class = true
      brace_level = 0
    end

    if in_class then
      table.insert(current_block, line)
      local open = select(2, line:gsub("{", ""))
      local close = select(2, line:gsub("}", ""))
      brace_level = brace_level + open - close

      if brace_level == 0 and line:find("}") then
        table.insert(class_blocks, table.concat(current_block, "\n"))
        current_block = {}
        in_class = false
      end
    end
  end

  local ts_results = {}
  for _, block in ipairs(class_blocks) do
    local converted = convert_single_class(block)
    if converted then
      table.insert(ts_results, converted)
    end
  end

  return table.concat(ts_results, "\n\n")
end

-- Convert current buffer content
function M.convert()
  local buf = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local csharp = table.concat(lines, "\n")

  local ts_output = M.cs_to_ts_all(csharp)
  local ts_lines = vim.split(ts_output, "\n")

  vim.cmd("vnew")
  vim.bo.filetype = "typescript"
  vim.api.nvim_buf_set_lines(0, 0, -1, false, ts_lines)
end

-- Copy converted interfaces to clipboard
function M.copy_to_clipboard()
  local buf = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local csharp = table.concat(lines, "\n")

  local result = M.cs_to_ts_all(csharp)
  vim.fn.setreg("+", result)
  vim.notify("Copied TypeScript interfaces to clipboard", vim.log.levels.INFO)
end

-- Register user commands
function M.setup(opts)
  vim.api.nvim_create_user_command("CsToTs", M.convert, {
    desc = "Convert current C# file to TypeScript interface(s)",
  })

  vim.api.nvim_create_user_command("CsToTsCopy", M.copy_to_clipboard, {
    desc = "Copy C# classes as TypeScript interfaces to clipboard",
  })
end

return M
