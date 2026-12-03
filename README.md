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

# Basic `.apr` file structure
==TODO: This==

---

# `.apr` file specifications

> [!NOTE]
> This may seem like a lot, but a lot of this is just specifics you don't need to know for regular usage.
> It is designed to be similar to other languages such as TOML.


## Whitespace
- Tabs are equivalent to spaces
- Multiple spaces are the same as one space
- Extra spaces at the start and end of a line is ignored
    - It is recommended to use indentation to make your files easier to read

## Comments
C-style comments can be used (except when inside a string), those being;

- Marking the rest of a line as a comment with `//`
- Marking part of a line as a comment with `/*` and `*/`

For example;

```c
// Comment
file contents // Another comment
file /* Comment */ contents
/*
Multiline
Comment
*/
string "// Not a comment"
/* Another
Multiline
Comment */
```

## Types
These types are not used by themselves but instead are used in different places throughout the files. It will be explained which types are usable where, as only a subset of types is usable depending on the place.

- Numbers e.g. `123`
    - Leading zeros and `+` are allowed but discouraged, e.g. `0123`, `+12` (leading zeros are fine in numbers with different bases though)
    - `+0` and `-0` are equivalent to `0`
    - Numbers of bases 2, 8, or 16 e.g. `0b0110`, `0o755`, `0xdeadBEEF` (capitalisation does not matter for digits, and leading `+` and `-` are not allowed)
    - Negative and floating point numbers, e.g. `-12.5` (`.5` is equivalent to `0.5`, but `7.` is invalid)
    - Separators (that will be ignored), e.g. `1_22_333`, `0xdead_beef`, `1_200.43_25` (separator must have at least one digit on either side)
- Boolean/Null values; `true`, `false`, `null`/`none` (must be lower-case)
- Strings (see below)
- Bare string types (see below)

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
```py
str1 = "The quick brown fox jumps over the lazy dog."

str2 = """
The quick brown \


  fox jumps over \
    the lazy dog."""

str3 = """\
       The quick brown \
       fox jumps over \
       the lazy dog.\
       """
```

### Bare string types
Bare strings do not need to be contained within quotes but have a more strict structure depending on the usage.

- Names: only contain ASCII letters, digits, underscores and dashes (`A-Za-z0-9_-`) and must start with a letter or underscore.
- File paths: only contain ASCII letters, digits, underscores, dots, dashes, forward slashes and plus (`A-Za-z0-9_\.\/+-`). They can start with anything.


## Headers
Headers are square brackets on a line by themselves.
The "contents" (everything that comes after a header until the next header or end of file) depends on what the header is.

Whitespace at the start and end of a header is also ok and will be ignored (e.g. `[ header ]`)

### Including files
All files are sandboxed, so dependencies will need to be reincluded in each file that needs them (but it will be cached), although if an included file has itself a (non-private) include, everything from both files will be available (unless it is a private include). This works for any depth up until the recursion limit, and will crash when reached or when infinite loops are present.

File inclusions are collected first before any other file contents are evaluated, so where in the file it is included will not matter.

`[include filename.apr]`

Includes the provided file's contents in that place. Filenames are relative to the file it is defined in. If a file is not found it is skipped (with a warning).
This should not have any contents.

The filename is a `file path bare string` type or regular `string` type.

`[private include filename.apr]`

Same, but if another file includes this one, the contents of `filename.apr` will not be present for it.

Examples:

```
[include ../hi.apr]
    [ private include file.apr ]
[ include   "*special*\"file\".apr" ]
[include './file\name.apr']
```

#### Including level files
Use an `include` header to include the file. This will make all levels accessible from that file.
You can then use a `level` object to include levels in other levels.
If you want one large map, it is a good idea to split it into smaller levels in separate files (and potentially a subfolder) and have one main file include all of them.

### Level data
`[level MyLevel]`

The contents of this block define a "level" (self-contained area of map).

The level name is a `name bare string` type or regular `string` type.

2 levels cannot have the same name, even from imported files.

Excluding a level name (just `[level]`) marks the level the "main level" of the file.
It also is not visible when included to other files (meaning multiple files can each have a main level).

Level data is comprised of objects on new lines, where each contains first a name, then optionally any number of tags, then optionally arguments.
A tag can have a newline before it, and arguments can have newlines in the braces.
Here are examples of correct formatting (remember that all indentation after newlines will be stripped);

```
mytype:.cls@1,1("argument one")

    mytype2
    : $obj .cls1
    @ 1, 1

mytype3 @10, 10 (
    "argument one",
    12345,
    "Argument 2",
)
```

#### Tags
- `:from` - an object to 'extend from' - this new object's origin will be the same as this one's. Otherwise, will use (0,0).
    - This uses object finding selectors (see below).
    - There can only be one of these per object.
- `@x, y` - move an object's origin from the otherwise used one (either 0,0 or if use the from, that object's origin)
    - There can only be one of these per object.
- `#class` - add "classes" to the object (no effect, and can be named anything - only used for later finding the object with selectors)
    - There can be any number of these per object, but only one of each class maximum (e.g. `#class#class` is invalid)

#### Arguments
Arguments are contained within `()` brackets, and should be as defined in the declaration.

Just like python there are arguments that are positional, keyword, or either, and are used in the same way (e.g. `(arg1, arg2, key:keyarg)`). Positional arguments cannot come after keyword arguments.

Using an empty argument will use the default for that positional argument, allowing (but not encouraged) required positional arguments after optional ones. An example is: `(arg1, , arg3)`

#### Object finding selectors
An object finding selector uses as many of the following stuck together as necessary;
- `.class` finds an object with that class name
- `$type` finds an object with that type

It scans every object *above this one* to find one which fits all the criteria.

For example;
`.cls.cls2$mytype` finds the first object above this one which has both class `cls` and `cls2` and is of type `mytype`.


### Tileset declarations

### Tile group declarations

### Object declarations
`[decl obj MyObj]`

Or `[decl obj:ParentObject MyObject]` to copy all keys from an existing object

Objects have properties, which are defined after the header on new lines.
Each property line has a prefix to discern how it can be referenced.
Arguments are in order of how they must be used.

The prefix can be `>` (and can have multiple names, e.g. "`> name`" or "`> name1 name2 ...`") to pull properties from the parent to use in this object's arguments. If optional arguments are not pulled from the parent they will use their defaults, and if required arguments are not pulled from the parent it will error.

Otherwise the prefix can be either `-` (for positional arguments), `:` (for keyword arguments), or `#` (for unsettable arguments - only really useful when) and optionally include a default value; for example: `- name` or `: name default`.

If a name is overridden (including if you bring it with `>` and then define it again) it will error, but if a name is overridden from a parent property it will use the new specifications instead (including adding/removing the default).


#### Built-in objects
- `point` - A point, does not display anything.
- `level` - Import another level file and start its origin here


## Best practices
Please utilise points!! The best way to implement something like this is to have a hierarchal structure, where there are some points laying out the groundwork of the stage that are related to each other, then some sub-points laying out individual "features" relative to their main points, then the objects relative to their sub-points.
This method will allow you to move objects without it disrupting everything.

It's also a good idea to utilise multiple files for multiple levels, splitting declarations by category, etc.


---

## API reference

