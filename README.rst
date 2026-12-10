Wedie
=====

Wedie is a minimal native macOS plain-text editor. It opens with an empty
document, provides a full-window writing area, and keeps character count,
encoding, and line-ending information in a small status bar. Settings include
five themes, editor text size, defaults for new documents, and an option to
hide the status bar, compact editor spacing, or hide the title bar and traffic
lights.

build & run
-------------

Requires macOS 14 or later and Swift 5.10 or later.

.. code-block:: sh

   nix develop
   just --list
   just run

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
