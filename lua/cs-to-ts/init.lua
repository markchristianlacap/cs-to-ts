-- cs-to-ts.nvim
-- A Neovim plugin to convert C# class definitions to TypeScript interfaces
--
-- This plugin provides commands to convert C# classes to TypeScript interfaces,
-- either opening them in a new buffer or copying to clipboard.

local M = {}

-- Default configuration
local config = {
  -- Whether to convert property names to camelCase
  camel_case_properties = true,
  -- Whether to preserve comments from C# code
  preserve_comments = false,
  -- Custom type mappings (can be extended by users)
  type_mappings = {},
}

-- Built-in C# to TypeScript type mappings
local DEFAULT_TYPE_MAP = {
  -- Numeric types
  int = "number",
  long = "number",
  short = "number",
  byte = "number",
  sbyte = "number",
  uint = "number",
  ulong = "number",
  ushort = "number",
  float = "number",
  double = "number",
  decimal = "number",
  
  -- Boolean
  bool = "boolean",
  
  -- String and character types
  char = "string",
  string = "string",
  
  -- Common .NET types
  Guid = "string",
  DateTime = "string",
  DateTimeOffset = "string",
  TimeSpan = "string",
  Uri = "string",
  
  -- Special types
  ["byte%[%]"] = "Uint8Array",
  object = "any",
  dynamic = "any",
  var = "any",
}

-- Get the effective type map (default + user custom mappings)
local function get_type_map()
  local type_map = vim.tbl_extend("force", DEFAULT_TYPE_MAP, config.type_mappings)
  return type_map
end

-- Convert C# type to TypeScript type
local function convert_type(cstype)
  local type_map = get_type_map()
  
  -- Remove nullable marker and track it
  local optional = cstype:find("?") and "?" or ""
  cstype = cstype:gsub("%?", "")
  
  -- Check for special array types first (like byte[])
  if cstype == "byte[]" then
    return "Uint8Array", optional
  end
  
  -- Check for array syntax
  if cstype:match("%[%]$") then
    local arr_type = cstype:match("([%w_<>]+)%[%]")
    local base_type = convert_type(arr_type)
    return base_type .. "[]", optional
  end
  
  -- Check for Dictionary<TKey, TValue>
  local key, val = cstype:match("Dictionary<([%w_]+),%s*([%w_]+)>")
  if key and val then
    local key_type = type_map[key] or key
    local val_type = type_map[val] or val
    return "{ [key: " .. key_type .. "]: " .. val_type .. " }", optional
  end
  
  -- Check for IEnumerable<T>, ICollection<T>, IList<T>, List<T>
  local inner = cstype:match("I?E?n?u?m?e?r?a?b?l?e?<?([%w_]+)>?")
    or cstype:match("I?L?i?s?t?<?([%w_]+)>?")
    or cstype:match("I?C?o?l?l?e?c?t?i?o?n?<?([%w_]+)>?")
  if inner and cstype:match("^I?[EC][onlu]") then
    local inner_type = type_map[inner] or inner
    return inner_type .. "[]", optional
  end
  
  -- Check for generic List<T>
  inner = cstype:match("List<([%w_]+)>")
  if inner then
    local inner_type = type_map[inner] or inner
    return inner_type .. "[]", optional
  end
  
  -- Check for Task<T> or other generic types (convert to inner type)
  inner = cstype:match("Task<([%w_]+)>")
  if inner then
    return convert_type(inner)
  end
  
  -- Look up in type map or use as-is
  return type_map[cstype] or cstype, optional
end

-- Convert property name to camelCase if configured
local function convert_property_name(name)
  if not config.camel_case_properties then
    return name
  end
  
  -- Keep acronyms (2+ consecutive uppercase letters) as-is
  if name:match("^[A-Z][A-Z]") then
    return name
  end
  
  -- Convert PascalCase to camelCase
  return name:sub(1, 1):lower() .. name:sub(2)
end

-- Convert a single C# class block to a TypeScript interface
local function convert_single_class(block)
  local ts_lines = {}

  -- Match class declaration with optional base class/interfaces
  local class_name, base_class = block:match("class%s+([%w_<>]+)%s*:%s*([%w_<>]+)")
  if not class_name then
    class_name = block:match("class%s+([%w_<>]+)")
  end
  
  if not class_name then
    vim.notify("Could not parse class name from block", vim.log.levels.WARN)
    return nil
  end

  -- Build interface header
  local header = "export interface " .. class_name
  if base_class then
    header = header .. " extends " .. base_class
  end
  table.insert(ts_lines, header .. " {")

  -- Parse properties
  for line in block:gmatch("[^\r\n]+") do
    -- Match property declarations (public Type Name { get; set; })
    local cstype, name = line:match("^%s*public%s+([%w_%[%]?<>,%s]+)%s+([%w_]+)%s*[%{;=]")
    
    -- Also match simple field declarations
    if not cstype or not name then
      cstype, name = line:match("^%s*[%w%s]+%s+([%w_%[%]?<>,%s]+)%s+([%w_]+)%s*[;=]")
    end

    if cstype and name then
      -- Trim whitespace
      cstype = cstype:match("^%s*(.-)%s*$")
      name = name:match("^%s*(.-)%s*$")
      
      -- Convert type
      local tstype, optional = convert_type(cstype)
      
      -- Convert property name
      local ts_name = convert_property_name(name)

      table.insert(ts_lines, string.format("  %s%s: %s;", ts_name, optional, tstype))
    end
  end

  table.insert(ts_lines, "}")
  return table.concat(ts_lines, "\n")
end

-- Extract and convert all C# class blocks in a file
-- Handles multiple classes with proper brace tracking
function M.cs_to_ts_all(csharp)
  if not csharp or csharp == "" then
    vim.notify("No C# code provided", vim.log.levels.WARN)
    return ""
  end
  
  local class_blocks = {}
  local in_class = false
  local brace_level = 0
  local current_block = {}

  for line in csharp:gmatch("[^\r\n]+") do
    -- Detect class declaration
    if line:match("^%s*public%s+class%s+") or line:match("^%s*internal%s+class%s+") or line:match("^%s*class%s+") then
      -- Save previous class if any
      if in_class and #current_block > 0 then
        table.insert(class_blocks, table.concat(current_block, "\n"))
        current_block = {}
      end
      in_class = true
      brace_level = 0
    end

    if in_class then
      table.insert(current_block, line)
      
      -- Track brace levels
      local open = select(2, line:gsub("{", ""))
      local close = select(2, line:gsub("}", ""))
      brace_level = brace_level + open - close

      -- End of class when braces balance
      if brace_level == 0 and line:find("}") then
        table.insert(class_blocks, table.concat(current_block, "\n"))
        current_block = {}
        in_class = false
      end
    end
  end

  -- Convert all class blocks
  local ts_results = {}
  for _, block in ipairs(class_blocks) do
    local converted = convert_single_class(block)
    if converted then
      table.insert(ts_results, converted)
    end
  end

  if #ts_results == 0 then
    vim.notify("No classes found to convert", vim.log.levels.WARN)
    return ""
  end

  return table.concat(ts_results, "\n\n")
end

-- Convert current buffer content and open in a new vertical split
function M.convert()
  local buf = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local csharp = table.concat(lines, "\n")

  local ts_output = M.cs_to_ts_all(csharp)
  
  if ts_output == "" then
    return
  end
  
  local ts_lines = vim.split(ts_output, "\n")

  -- Open new vertical split
  vim.cmd("vnew")
  vim.bo.filetype = "typescript"
  vim.api.nvim_buf_set_lines(0, 0, -1, false, ts_lines)
  
  vim.notify("Converted " .. vim.fn.line("$") .. " lines to TypeScript", vim.log.levels.INFO)
end

-- Copy converted interfaces to clipboard
function M.copy_to_clipboard()
  local buf = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local csharp = table.concat(lines, "\n")

  local result = M.cs_to_ts_all(csharp)
  
  if result == "" then
    return
  end
  
  vim.fn.setreg("+", result)
  vim.notify("Copied TypeScript interfaces to clipboard", vim.log.levels.INFO)
end

-- Setup function to configure the plugin
-- @param opts table: Configuration options
--   - camel_case_properties: boolean (default: true)
--   - preserve_comments: boolean (default: false)
--   - type_mappings: table (additional custom type mappings)
function M.setup(opts)
  -- Merge user config with defaults
  config = vim.tbl_deep_extend("force", config, opts or {})
  
  -- Register user commands
  vim.api.nvim_create_user_command("CsToTs", M.convert, {
    desc = "Convert current C# file to TypeScript interface(s) in a new split",
  })

  vim.api.nvim_create_user_command("CsToTsCopy", M.copy_to_clipboard, {
    desc = "Copy C# classes as TypeScript interfaces to clipboard",
  })
end

return M
