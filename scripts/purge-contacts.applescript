#!/usr/bin/env osascript

-- ---
-- description: Deletes all contacts in Apple's address book
-- ---

-- Compare with:
-- [Applescript to delete contacts from list](https://stackoverflow.com/questions/34597662)

-- ---

tell application "Contacts"
    if not running then activate
    set thePersons to every person
    repeat with thePerson in thePersons
        delete thePerson
    end repeat
    -- quit
    save
end tell
