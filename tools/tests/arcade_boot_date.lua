-- Lethal Enforcers (arcade): hold Test at power-on; the EEPROM check screen ends with the build date (from $FD00).
-- MAME=K:\Emulators\MAMEUI64\mameui.exe python D:/repos/nbajam/tools/emu/mame.py lethalen tools/tests/arcade_boot_date.lua roms
-- Any set name works (lethalenux, lethalenj, ...). MAME draws this game upside down; flip the shot to read it.
keep({"Service Mode"})
wait(240) shot("eeprom_date")
