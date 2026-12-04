# ApriLvl
A way of designing & creating game levels with an entirely text-based approach!

Made specifically for Python using the Apricot engine.

## Sample
Sample usage is provided in `sample/`, to run it use `python3 sample`

This can be easily ran on Nix (and installs all dependencies) with
```sh
nix-shell --run 'python3 sample'
```

## Requirements
- Python 3.11+
- Linux or Windows (although I don't test on Windows but it *should* still work...)
- `pip install "git+https://github.com/Tsunami014/Apricot.git"` (maybe use a virtual environment to be easier)


---

# Basic `.apr` file format

---

# `.apr` file specifications

## Whitespace
- Tabs are equivalent to spaces
- Multiple spaces are the same as one space
- Extra spaces/indentation at the start and end of a line is ignored
    - It is recommended to use indentation consistently to make your files easier to read
- None of these rules apply inside strings

## Comments
C-style comments can be used (except when inside a string), those being;

- Marking the rest of a line as a comment with `//`
- Marking multiple lines as a comment with `/*` and `*/`

For example; (not valid code, just demonstrative)

```
// Comment
file contents // Another comment
/*
Multiline
Comment
*/
string "// Not a comment" /* Another
Multiline
Comment */
```

Note that comments before the end of a line (i.e. having non-comment file contents after a closing `*/`) is not allowed. This includes; (not valid code, just demonstrative)

```
file /* Invalid comment */ contents

/*
Invalid comment
*/ file contents
```

Comments also do not nest.

## Types
These types are not used by themselves but instead are used in different places throughout the files. It will be explained which types are usable where, as only a subset of types is usable depending on the place.

- Numbers e.g. `123`
    - Leading zeros are allowed, e.g. `0123` and `0x02FA`
    - Prefixing with `+` is allowed but discouraged, e.g. `+12`
    - `+0` and `-0` are equivalent to `0`
    - Numbers of bases 2, 8, or 16 e.g. `0b0110`, `0o755`, `0xdeadBEEF` (capitalisation does not matter for digits, and leading `+` and `-` are still allowed, e.g. `-0xFF`)
    - Negative and floating point numbers, e.g. `-12.5` (`.5` is equivalent to `0.5`, but `7.` is invalid)
    - Separators (that will be ignored), e.g. `1_22_333`, `0xdead_beef`, `1_200.43_25` (separator must have at least one digit on either side)
- Boolean/Null values; `true`, `false`, `none` (must be lower-case)
- Strings (see below)

- Name (a special type, only used in certain places; see below)

### Strings
Do not use strings for storing binary data, instead use encoding strategies such as base64 or hexadecimal numbers.

- Literal strings are surrounded in `'`, and escape codes will not work (e.g. `'Hi \t\'` will be literally `Hi \t\`)
- Basic strings are surrounded in `"`, and the following escape codes will work:

```
\b         - backspace       (U+0008)
\t         - tab             (U+0009)
\n         - linefeed        (U+000A)
\f         - form feed       (U+000C)
\r         - carriage return (U+000D)
\e         - escape          (U+001B)
\"         - quote           (U+0022)
\\         - backslash       (U+005C)
\xHH       - unicode         (U+00HH)
\uHHHH     - unicode         (U+HHHH)
\UHHHHHHHH - unicode         (U+HHHHHHHH)
```

- Multiline literal strings are surrounded in `'''` and escape codes will not work
- Multiline basic strings are surrounded in `"""` and the same escape codes from before will work. Additionally, including `\` as the last non-whitespace character in a line will trim that and all whitespace until the next non-whitespace character or the end of the string.

For *both types* of multiline strings, a newline immediately following the opening delimiter will be trimmed (all other whitespace will remain, except when `\` is used in basic multiline strings as seen above).

For example the following are exactly identical:
```
"The quick brown fox jumps over the lazy dog."

"""
The quick brown \


  fox jumps over \
    the lazy dog."""

"""\
       The quick brown \
       fox jumps over \
       the lazy dog.\
       """
```

### Name types
The name type is only used in certain places.
It may only contain ASCII letters, digits, underscores and dashes (`A-Za-z0-9_-`), and must start with a letter or underscore.
They do not need to be surrounded by anything (unlike a string).


## Frontmatter
Frontmatter is the contents before the first header. These are special instructions only able to be used here.
There is one instruction per line.

### Including files
All files only contain what is in the file and what is included (and what is non-privately included from those files, etc. etc. until the recursion limit or an infinite loop where it will error).
If a file is included in multiple places it will be cached (also meaning there will be no duplicate name issues).

File inclusions are collected first before any other file contents are evaluated, so where in the file it is included will not matter.

`include "filename.apr"`

Includes the provided file's contents to be usable in the current file (and all files that import this). Filenames are relative to the file it is defined in. If a file is not found it will error.

The filename must be a `string` type.

`private include "filename.apr"`

Same, but if another file includes this one, the contents of `filename.apr` will not be present for it.

Examples:

```
include "file.apr"
include "../special%\"fil[e]\".apr"
private include './filename.apr'
```

Absolute paths (starting from `/`) are allowed but HEAVILY discouraged.

#### Including levels
You can use a `level` object to use levels in other levels, and you can also `include` the levels from other files.
If you want one large map, it is a good idea to split it into smaller levels in separate files (and potentially a subfolder) and have one main file include all of them.


## Headers
Headers are square brackets on a line by themselves.
The "contents" (everything that comes after a header until the next header or end of file) depends on what the header is.

Whitespace at the start and end of a header is also ok and will be ignored (e.g. `[ header ]`)

### Level data
`[level MyLevel]`

The contents of this block define a "level" (self-contained area of map).

The level name is a `name` or `string` type.
2 levels cannot have the same name, even from imported files.

Level data is comprised of multiple object definitions, each of which contains;
- The object name to instantiate (prefixed with `;`)
- Any number of tags
- Any number of arguments

These are all separated by at least one whitespace character.

Here are examples of suggested formatting; (you are free to do whatever, but please make it consistent!) (The last is my favourite)

```
;point #main +1,1
    ;mytype2 (5,-4) @main arg=Hello arg2=false

    ;mytype
        @main
        #obj1
        (10,10)
        arg="Hello, World"

    ;mytype2 :obj1 @main (2,3)
        arg2=true
        arg3=123.456
```

#### Tags
These can be in any order (including multiples; e.g. `#class1:selector#class2` is valid, but it is recommended to keep similar tags together).

- `:selector` - copies *all arguments* (*not tags*) from the object found by the object finding selector (see below) `selector`
    - It only copies arguments that are shared by the same base class
    - There can only be one of these max per object
- `@selector` - copies *only the global position* from the object found by the object finding selector `selector` (see below for object finding selectors)
    - There can only be one of these max per object
- `(x,y)` - move an object's origin from the otherwise used one (either 0,0 or if `@selector` is used then offsets from that position)
    - `x` and `y` must be `number` types and separated by a comma with no whitespace.
    - There can only be one of these per object
- `#class` - add "classes" to the object (only acts as a selector, apart from that has no effect)
    - Classes must be a `name` type.
    - There can be any number of these per object, but only one of each class maximum (e.g. `#class#class` is invalid)

#### Arguments
Arguments are key value pairs separated by `=` (and no whitespace).

The left hand side must be a `name` type, and the right hand side can be any type (including `name` types -  they are inferred as strings)

#### Object finding selectors
An object finding selector is a comma separated (no whitespace) list of `name` types, each naming a `#class` (without the `#`).
Each object *above this one* is scanned (nearest first) to find one which has every class from the selector's list.

It is preferred to have more specific classes than more selectors.
In some cases it's best to use more unique classes, in other cases it's best to use multiple generic classes (and in some cases it's good to have both); find whatever works best for what you're doing.


### Tileset declarations

### Tile group declarations

### Object declarations
`[decl obj MyObj]`

Or `[decl obj:ParentObject MyObject]` to copy all arguments from an existing object (extending it)

Object names are the `name` type.
2 objects cannot have the same name, even from imported files or builtin objects.

The contents under this header are whitespace separated argument names (and optional defaults, separated by `=` and no whitespace).
These can also be suffixed with `,` for readability, though if you are doing this you should suffix everything with `,` and not only some.
Argument names are the `name` type.

All arguments from the parent object are inherited.
No arguments can have the same name, unless it is an argument from a parent class in which case it will have its default value overridden or removed according to the new definition (but will still count as the same attribute for `:from` tags)


#### Built-in objects
- `point` - A point, does not display anything
- `level` - Use another level at that position
    - `name="LvlName"` - The name of the level to load


## Best practices
Please utilise points!! The best way to implement something like this is to have a hierarchal structure, where there are some points laying out the groundwork of the stage that are related to each other, then some sub-points laying out individual "features" relative to their main points, then the objects relative to their sub-points.
This method will allow you to move objects without it disrupting everything.

It's also a good idea to utilise multiple files for multiple levels, splitting declarations by category, etc.


---

## API reference

