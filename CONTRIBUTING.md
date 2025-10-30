# Contributing to cs-to-ts.nvim

Thank you for your interest in contributing to cs-to-ts.nvim! This document provides guidelines and information for contributors.

## How to Contribute

### Reporting Bugs

If you find a bug, please create an issue on GitHub with:
- A clear description of the problem
- Steps to reproduce the issue
- Expected behavior vs actual behavior
- Your Neovim version and plugin configuration
- Sample C# code that demonstrates the issue

### Suggesting Features

Feature suggestions are welcome! Please create an issue describing:
- The feature you'd like to see
- Why it would be useful
- Example use cases
- How it might work (if you have ideas)

### Code Contributions

1. **Fork the repository** and create a new branch for your feature or fix
2. **Write clear code** following the existing style
3. **Test your changes** with various C# examples
4. **Update documentation** if you're adding features or changing behavior
5. **Submit a pull request** with a clear description of your changes

## Development Setup

### Prerequisites

- Neovim 0.7+ (plugin uses modern Lua APIs)
- Basic knowledge of Lua and Neovim plugin development

### Local Testing

1. Clone the repository:
   ```bash
   git clone https://github.com/markchristianlacap/cs-to-ts.git
   cd cs-to-ts
   ```

2. Add to your Neovim config for testing:
   ```lua
   -- In your init.lua or plugin config
   vim.opt.runtimepath:append("~/path/to/cs-to-ts")
   require("cs-to-ts").setup()
   ```

3. Test with the examples in the `examples/` directory

### Code Structure

- `lua/cs-to-ts/init.lua` - Main plugin code
  - `convert_type()` - Converts C# types to TypeScript types
  - `convert_single_class()` - Converts a single C# class
  - `cs_to_ts_all()` - Main conversion function
  - `setup()` - Plugin configuration
- `plugin/cs-to-ts.lua` - Auto-loading configuration
- `examples/` - Sample C# files for testing

## Style Guidelines

### Lua Code Style

- Use 2 spaces for indentation
- Use clear, descriptive variable names
- Add comments for complex logic
- Follow existing patterns in the codebase

### Documentation

- Keep README.md up to date
- Document new configuration options
- Provide examples for new features
- Update the type conversion table for new mappings

## Testing Your Changes

Before submitting, test your changes with:

1. **Simple cases** - Basic types and properties
2. **Complex cases** - Nested generics, multiple classes
3. **Edge cases** - Empty classes, unusual formatting
4. **Existing examples** - Ensure `examples/sample.cs` still works

## What to Contribute

### Ideas for Contributions

- **Type mappings** - Add support for more C# types
- **Features**
  - Support for enums
  - Support for nested classes
  - Comment preservation
  - Record types support
  - Attribute handling
- **Error handling** - Better error messages and validation
- **Performance** - Optimize for large files
- **Documentation** - Improve examples and guides

### Out of Scope

- Converting methods or function signatures
- Full C# parser implementation
- Support for non-class types (interfaces, structs as different output)

## Questions?

If you have questions about contributing, feel free to:
- Open an issue on GitHub
- Start a discussion in the repository

Thank you for contributing!
