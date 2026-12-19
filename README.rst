WeDie
=====

The Simplest Text Editor for Minimalists.

Wedie is a superminimal native macOS plain-text editor. It opens with an empty
document, provides a full-window writing area, and keeps character count,
encoding, and line-ending information in a small status bar. Saved documents
autosave in place as you edit. The menu bar provides theme selection, text
size, minimalist options (disabling everything and making the window a 
singular box for text and thats it), and defaults for new documents.

build & run
-------------

Requires macOS 14 or later and Swift 5.10 or later.

.. code-block:: sh

   nix develop
   just --list
   just run

Use ``File > Open File…`` or ``Command-O`` to open a plain-text file in the
current window. New documents need to be saved once before autosaving can
write them to a location. With the title bar hidden, windows are borderless and
``Command-T`` opens a separate window instead of creating a tab.

tasks
------------

.. code-block:: sh

   just build
   just test
   just check
   just app
   just run
   just dmg

The ``dmg`` task creates ``dist/Wedie.dmg`` with the app and an Applications
shortcut.

application modes
-----------------

The app bundle includes two independent editors. Choose ``WeDie`` or
``WeDie (Again)`` from the ``Application Mode`` menu to restart into the other
mode. WeDieAgain is a code editor with syntax coloring for Swift, Python,
JavaScript, TypeScript, Rust, and JSON. It includes a folder explorer, file
tabs, multi-file opening, a clickable code minimap, and language selection.
File operations and five-second autosave are in the ``File`` menu;
theme, text size, explorer, status bar, and editing preferences are in the
``Editor`` menu. Explorer context menus provide file, folder, and workspace
actions.

Theme, status-bar visibility, and title-bar visibility are shared between both
modes. Text size, indentation, and editor-specific options remain independent.
