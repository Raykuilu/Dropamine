-- CHANGELOG.md sert de corps à la release GitHub, limité à 125 000 octets (la 3.20.0 l'avait dépassé).
-- Au-delà de 100 000 : déplacer les plus anciennes versions dans docs/CHANGELOG-archive.md (non empaqueté).
-- Usage, depuis la racine de l'addon : lua tests/changelog_size.lua   (code de retour 1 en cas d'échec)
local MAX = 100000
local f = assert(io.open("CHANGELOG.md", "rb"))
local size = f:seek("end")
f:close()
if size > MAX then
  print(("ÉCHEC : CHANGELOG.md fait %d octets (plus de %d) : archiver les anciennes versions"):format(size, MAX))
  os.exit(1)
end
print(("changelog_size : OK (%d octets)"):format(size))
