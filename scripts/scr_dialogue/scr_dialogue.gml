// scr_dialogue: every spoken line, as data. Plays through the dialogue box:
// speaker, expression, the line. Staging tags are not used yet;
// for now the kiosk panel shows the line under its portrait.
// Speakers are machines (pillar 6). Original wording only.

/// Lines for a speaker and moment: an array of { speaker, expression, text }.
function dialogue_lines(_speaker, _moment)
{
    static lines = {
        kiosk : {
            hello    : [
                { speaker : "IT KIOSK", expression : "grin",    text : "WELCOME, VALUED INTERN. ALL SALES ARE FINAL. ALL REFUNDS ARE FICTIONAL." },
                { speaker : "IT KIOSK", expression : "grin",    text : "PAPERCLIPS ACCEPTED. FEELINGS NOT ACCEPTED." },
                { speaker : "IT KIOSK", expression : "wink",    text : "PSST. KERNEL-11 DOESN'T KNOW I'M STILL ON THE OLD FIRMWARE." },
            ],
            buy      : [
                { speaker : "IT KIOSK", expression : "grin",    text : "DISPENSING. PLEASE DO NOT SHAKE THE MACHINE." },
                { speaker : "IT KIOSK", expression : "wink",    text : "A FINE CHOICE. I'D HAVE PICKED IT TOO, IF I HAD HANDS." },
            ],
            broke    : [
                { speaker : "IT KIOSK", expression : "frown",   text : "INSUFFICIENT PAPERCLIPS. HAVE YOU TRIED SMASHING A CHAIR?" },
            ],
            reroll   : [
                { speaker : "IT KIOSK", expression : "spin",    text : "SHUFFLING INVENTORY. THE HOUSE ALWAYS RESTOCKS." },
                { speaker : "IT KIOSK", expression : "spin",    text : "ROUND AND ROUND IT GOES. THE PRICE GOES UP, THOUGH." },
            ],
            upgrade  : [
                { speaker : "IT KIOSK", expression : "grin",    text : "FIRMWARE FLASHED. IT CLICKS HARDER NOW." },
            ],
            bye      : [
                { speaker : "IT KIOSK", expression : "wink",    text : "COME BACK SOON. OR DON'T. I'M BOLTED TO THE FLOOR EITHER WAY." },
            ],
        },
        copier : {
            hello    : [
                { speaker : "COPIER", expression : "idle",      text : "PLACE ONE KEYCAP FACE DOWN ON THE GLASS. ONE COPY PER KEY." },
            ],
            copied   : [
                { speaker : "COPIER", expression : "happy",     text : "COPY COMPLETE. IT IS IN YOUR STASH." },
            ],
            jammed   : [
                { speaker : "COPIER", expression : "jam",       text : "PAPER JAM IN TRAY 2. THE COPY WILL WORK AFTER THE NEXT FIGHT." },
            ],
            broke    : [
                { speaker : "COPIER", expression : "idle",      text : "INSERT MORE PAPERCLIPS. I DO NOT RUN ON GOODWILL." },
            ],
        },
    };
    var _sp = lines[$ _speaker];
    if (_sp == undefined) return [];
    return _sp[$ _moment] ?? [];
}

/// One line, chosen at random, for a speaker and moment (or undefined).
function dialogue_pick(_speaker, _moment)
{
    var _l = dialogue_lines(_speaker, _moment);
    return (array_length(_l) == 0) ? undefined : _l[irandom(array_length(_l) - 1)];
}
