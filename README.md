# ApriLvl
A way of designing & creating game levels with an entirely text-based approach!

Made specifically for Python using the Apricot engine.

`.apr`/`.aprgame` file specifications
---

The filetype `.apr` and `.aprgame` are functionally the same; however, `.aprgame` should be used as the main entrypoint for programs to use and `.apr` files should be only imported for ease of distinguishability.

These files contain multiple sections with headers similar to TOML, but the contents of each being different.

These files can also contain C-style comments `// ...` and `/* ... */`.

All indentation at the start of lines will be ignored, use it to your advantage :)

### Headers
A null header is a situation where anything declared will error as there is no header available, but it should not make it global.

#### Including files
`[include filename.apr]`

Includes the provided file's contents in that place. Filenames are relative to the file it is defined in. If a file is not found it is skipped (with a warning). Each file starts with a null header and after a file inclusion statement there is also a null header.

#### Level data
`[level levelname]`

Everything below this until the next header is part of the specified level levelname.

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

##### Tags
Can only have a max of one of each:
- `:from` - an object to 'extend from' - this new object's origin will be the same as this one's. Otherwise, will use (0,0).
    - This uses object finding selectors (see below).
- `@x, y` - move an object's origin from the otherwise used one (either 0,0 or if use the from, that object's origin)
- `#class` - add "classes" to the object (no effect, and can be named anything - only used for later finding the object with selectors)

##### Arguments
Arguments are contained within `()` brackets, and should be as defined in the declaration.

Just like python there are arguments that are positional, keyword, or either, and are used in the same way (e.g. `(arg1, arg2, key=keyarg)`). Positional arguments cannot come after keyword arguments.

Using an empty argument will use the default for that positional argument, allowing (but not encouraged) required positional arguments after optional ones. An example is: `(arg1, , arg3)`

Arguments can be:
- Numbers e.g. `123`, `0bA3c`, `-12.12`
- True, False, true, false, None, none, null
- `"Strings"` (expanding contents, e.g. `"Newline: \n \u00E9 Not the end: \" Actually the end: "`)
- `'Litera\l \s\t\rings'` (where everything inside is literal)
- `"""Multiline"""` (end a line with `\` to strip whitespace around and including the newline. Also expands contents.)
- `'''Multiline \ literal'''`

With multiline strings, if it starts with a newline, that is stripped from the result.

##### Object finding selectors
An object finding selector uses as many of the following stuck together as necessary;
- `.class` finds an object with that class name
- `$type` finds an object with that type

It scans every object above this one to find one which fits all the criteria.
For example;
`.cls.cls2$mytype` finds the first object above this one which has both class `cls` and `cls2` and is of type `mytype`.


### Declarations
If declared inside a header, will only be usable inside there. Otherwise (if defined above all headers and NOT in a null header), will be present globally.

#### Tileset declarations

#### Tile group declarations

#### Object declarations
To declare a new object, use `[[obj name]]` (or to copy all keys from to extend an existing object, use `[[obj name](from)]`)

Objects have properties, which are defined after the header on new lines.
Each property line has a prefix to discern how it can be referenced.
Arguments are in order of how they must be used.

The prefix can be `>` (and can have multiple names, e.g. "`> name`" or "`> name1, name2, ...`") to pull properties from the parent to use in this object's arguments. If optional arguments are not pulled from the parent they will use their defaults, and if required arguments are not pulled from the parent it will error.

Otherwise the prefix can be either `-` (for positional arguments) or `:` (for keyword arguments), and optionally include a default value; for example: `- name` or `: name default`.

If a name is overridden (including if you bring it with `>` and then define it again) it will error, but if a name is overridden from a parent property it will use the new specifications instead (including adding/removing the default).


### Built-in objects
- `point` - A point, does not display anything.


### Best practices
Please utilise points!! The best way to implement something like this is to have a hierarchal structure, where there are some points laying out the groundwork of the stage that are related to each other, then some sub-points laying out individual "features" relative to their main points, then the objects relative to their sub-points.
This method will allow you to move objects without it disrupting everything.

It's also a good idea to utilise multiple files for multiple levels, splitting declarations by category, etc.


API reference
---



---

## Sample
Sample usage is provided in `sample/`, to run it use `python3 sample`

This can be easily ran on Nix (and installs all dependencies) with
```
nix-shell --run 'python3 sample'
```

## Requirements
- Python 3.11+
- Linux or Windows (although I don't test on Windows but it *should* still work...)
- `pip install "git+https://github.com/Tsunami014/Apricot.git"` (maybe use a virtual environment to be easier)
