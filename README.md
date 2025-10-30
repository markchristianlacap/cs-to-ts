# cs-to-ts.nvim

A Neovim plugin that converts C# class definitions to TypeScript interfaces.

## Features

- 🚀 Convert C# classes to TypeScript interfaces with a single command
- 📋 Copy converted interfaces directly to clipboard
- 🔧 Configurable type mappings and property name conversion
- 📦 Support for common C# types (primitives, collections, generics)
- 🎯 Handle nullable types, arrays, and Dictionary types
- 🔄 Convert multiple classes at once
- 💡 Smart property name conversion (PascalCase to camelCase)

## Installation

### Using [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  "markchristianlacap/cs-to-ts",
  config = function()
    require("cs-to-ts").setup()
  end,
}
```

### Using [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
  "markchristianlacap/cs-to-ts",
  config = function()
    require("cs-to-ts").setup()
  end,
}
```

### Using [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'markchristianlacap/cs-to-ts'
```

Then in your `init.lua`:

```lua
require("cs-to-ts").setup()
```

## Usage

### Commands

- `:CsToTs` - Convert the current C# buffer to TypeScript interfaces and open in a new vertical split
- `:CsToTsCopy` - Convert and copy the TypeScript interfaces to clipboard

### Example

Given this C# code:

```csharp
public class User
{
    public int Id { get; set; }
    public string Name { get; set; }
    public string? Email { get; set; }
    public DateTime CreatedAt { get; set; }
    public List<string> Roles { get; set; }
}

public class UserProfile : User
{
    public string Bio { get; set; }
    public Dictionary<string, string> Metadata { get; set; }
}
```

Running `:CsToTs` will produce:

```typescript
export interface User {
  id: number;
  name: string;
  email?: string;
  createdAt: string;
  roles: string[];
}

export interface UserProfile extends User {
  bio: string;
  metadata: { [key: string]: string };
}
```

## Configuration

### Default Configuration

```lua
require("cs-to-ts").setup({
  -- Convert PascalCase property names to camelCase (default: true)
  camel_case_properties = true,
  
  -- Preserve comments from C# code (default: false, not yet implemented)
  preserve_comments = false,
  
  -- Add custom type mappings
  type_mappings = {
    -- Example: Map custom C# types to TypeScript types
    -- ["MyCustomType"] = "CustomTsType",
  },
})
```

### Custom Type Mappings

You can extend the built-in type mappings with your own:

```lua
require("cs-to-ts").setup({
  type_mappings = {
    ["MyCustomEntity"] = "ICustomEntity",
    ["BusinessId"] = "string",
  },
})
```

## Supported Type Conversions

### Primitive Types

| C# Type    | TypeScript Type |
|------------|-----------------|
| `int`      | `number`        |
| `long`     | `number`        |
| `short`    | `number`        |
| `byte`     | `number`        |
| `float`    | `number`        |
| `double`   | `number`        |
| `decimal`  | `number`        |
| `bool`     | `boolean`       |
| `string`   | `string`        |
| `char`     | `string`        |

### Common .NET Types

| C# Type           | TypeScript Type |
|-------------------|-----------------|
| `Guid`            | `string`        |
| `DateTime`        | `string`        |
| `DateTimeOffset`  | `string`        |
| `TimeSpan`        | `string`        |
| `Uri`             | `string`        |

### Collections

| C# Type              | TypeScript Type  |
|----------------------|------------------|
| `Type[]`             | `Type[]`         |
| `List<T>`            | `T[]`            |
| `IList<T>`           | `T[]`            |
| `IEnumerable<T>`     | `T[]`            |
| `ICollection<T>`     | `T[]`            |
| `Dictionary<K, V>`   | `{ [key: K]: V }` |

### Special Features

- **Nullable Types**: `int?` → `number?` (optional property)
- **Generics**: `Task<T>` → `T` (unwraps the inner type)
- **Arrays**: `int[]` → `number[]`
- **Nested Generics**: `List<List<int>>` → `number[][]` (recursive conversion)

## Key Bindings (Optional)

You can set up custom key bindings in your Neovim configuration:

```lua
vim.keymap.set("n", "<leader>ct", ":CsToTs<CR>", { desc = "Convert C# to TypeScript" })
vim.keymap.set("n", "<leader>cc", ":CsToTsCopy<CR>", { desc = "Copy C# as TypeScript" })
```

## Limitations

- Only converts public classes and properties
- Does not convert methods, constructors, or attributes
- Limited support for complex generic types
- Comments are not preserved (yet)
- Does not handle nested classes

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - see [LICENSE](LICENSE) file for details

## Acknowledgments

This plugin was created to simplify the workflow when working with C# backend APIs and TypeScript frontend applications.
