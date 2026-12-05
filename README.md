# ox-taskjuggler
Orgmode exporter for Taskjuggler. 

Please see this [tutorial](https://orgmode.org/worg/org-tutorials/org-taskjuggler.html) for an intro to taskjuggler and its orgmode exporter.

## Resource allocations and inheritance

An `:ALLOCATE:` property produces an `allocate` statement. The exporter does
not automatically emit `purge allocate`: TaskJuggler therefore inherits a
parent task's allocations and adds those specified by a child. For example:

```org
* PhD
:PROPERTIES:
:ALLOCATE: alex, desk1 {mandatory}
:END:
** Grant-funded period
:PROPERTIES:
:ALLOCATE: grant_slot {mandatory}
:END:
```

The child allocates `alex`, `desk1`, and `grant_slot`. This differs from
earlier exporter versions, which replaced inherited allocations whenever a
child had `:ALLOCATE:`. Review existing projects that depended on that
replacement when upgrading. Projects that need to discard inherited
allocations can use TaskJuggler's `purge allocate` in the generated TJP;
the exporter does not currently expose an Org property for that operation.

## Global TaskJuggler declarations in the Org file

Use an export block to keep a macro or other global TaskJuggler declaration
near the resources it describes:

```org
** Grant A PhD positions
#+begin_export taskjuggler
macro GrantAPhd [ position_1 { alternative position_2 mandatory } ]
#+end_export

*** Position 1
...
```

The exporter gathers these blocks from the document and inserts their contents
after the project declaration and configured global properties, before
accounts, resources and tasks. Only global TaskJuggler declarations belong in
these blocks; they are not inserted inside the surrounding resource or task.
Org's normal exclusion rules, including `:noexport:`, apply. A task can then
use `:ALLOCATE: ${GrantAPhd}`. The block defines text only: when the slots in
the pool change, update the macro's list of alternatives as well.

This placement is useful because TaskJuggler macros are global declarations
and must be defined before resources and tasks that use them. Keeping the
macro beside its position pool makes the Org source easier to maintain, but
would otherwise place the declaration inside that resource's section in the
exported plan. The exporter lifts `taskjuggler` blocks into the global section
to preserve the source organization while producing valid declaration order.
If all declarations are instead written at the top level, this relocation
feature is not necessary.

## 2025-08-14
In reply to [Issue #1](https://github.com/h-oll/ox-taskjuggler/issues/1), the exporter does not anymore create default resources and accounts when none are present, and don't allocate resources to tasks if none are allocated by the user. As a consequence, this breaks the tutorial in the sense that to obtain the first GANTT chart, the user needs to create at least one resource and allocates it to tasks. 

The reason behind the change, is that taskjuggler is performing checks and will detect missing allocations etc. I don't believe this is the role of the exporter to check a minor part of the overall structure of projects and then silently (and quite randomly) create defaults that are non configurable when this structure is not complete.
