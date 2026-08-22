# Shared paths for DriftwoodXI Steam Deck helpers.
# Sourced by play.sh / play-steam.sh / padconfig / install.

: "${DRIFTWOOD_ROOT:=${HOME}/ffxi}"
: "${DRIFTWOOD_PREFIX:=${DRIFTWOOD_ROOT}/pfx}"
: "${DRIFTWOOD_ASHITA:=${DRIFTWOOD_ROOT}/Ashita}"
: "${DRIFTWOOD_PROTON:=${HOME}/.local/share/Steam/compatibilitytools.d/GE-Proton11-5/files}"
: "${DRIFTWOOD_SERVER:=xi.driftwoodgaming.com}"
: "${DRIFTWOOD_SCRIPT:=driftwood-default.txt}"
: "${DRIFTWOOD_INI:=driftwoodxi-default.ini}"

# FFXI-supported Deck resolution (1280x800 is NOT valid in FFXI and greys the UI)
: "${DRIFTWOOD_WIDTH:=1280}"
: "${DRIFTWOOD_HEIGHT:=720}"

# Xbox 360 / Alternate Setup E (XInput)
: "${DRIFTWOOD_PADMODE:=1,1,0,0,0,1}"
: "${DRIFTWOOD_PADSIN:=8,9,13,12,10,0,1,3,2,15,-1,-1,14,-33,-33,32,32,-36,-36,35,35,6,7,5,4,11,-1}"

DRIFTWOOD_WINE="${DRIFTWOOD_PROTON}/bin/wine"
