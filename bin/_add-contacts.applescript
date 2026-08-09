#!/usr/bin/env osascript

-- ---
-- description:
--   Provides the core logic for `add-contacts.sh`
-- ---

-- NOTE: This script assumes that its first argument represents an absolute path

-- ---

on run argv
    set absPath to item 1 of argv
    -- Transforms component separator "/" to ":"
    set theFile to POSIX file absPath
    tell application "System Events"
        tell application "Contacts"
            -- Opens Contacts when necessary and activates the corresponding window
            activate
            -- Opens Ð and imports Ð vcf file
            open theFile
        end tell
        -- Confirms the import
        keystroke return
        -- NOTE: The follow command Ð although it has not the intended effect Ð
        -- would actually be more precise:
        --   click UI element "Add" of window 1 of application process "Contacts"
    end tell
end run
