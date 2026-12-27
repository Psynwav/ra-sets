// Space Jam
// #ID = 684

//Checks if the loading screen is shown
//Useful as a Delta/Mem to check the first frame of a newly loaded scene
function isLoading() { return dword(0x079110) == 1 }
function finishedLoading() { return prev(isLoading()) && !isLoading() }

//Most scenes start with a fade in, this is useful as a timer for how long the user has been on a scene
//Using this for the Space Race achievements and leaderboard, as no in-game timer exists for it
function FadeTimer() { return dword(0x079588)}
function GameTimer() { return FadeTimer() > prev(FadeTimer())}

//Check that none of the cheats are active
//Also goaltending because that's basically cheating
function cheatGravity() { return dword(0x07919c) != 2 }
function cheatTuneSquadSize() { return dword(0x0796c4) != 1 }
function cheatMonstarsSize() { return dword(0x0796ac) != 1 }
function optionGoaltending() { return byte(0x0784c7) == 1 }

function cheatsOff() {return !cheatGravity() && !cheatTuneSquadSize() && !cheatMonstarsSize() && optionGoaltending()}

//Checks all 8 (???) player slots, if the byte is 0x00 = Tune Squad, 0x01 = Monstars, 0xff = not used
//Checks all slots via Bit1 to see if it's set to 1, if it is, then that controller slot isn't being used
//Therefore, if all slots added up is 7, the user is playing solo
//The devs let the user play solo on any of the 8 controller slots so this is how I'm checking for that
function singlePlayer() {

    pl = 0

    for i in range(0, 7, 1) {
        pl = pl + byte(0x078ff4+i)/0x80
    }
    
    return pl == 7
}

//0x078f44 = Tune Squad Players
//0x078f4c = Monstars Players
//These are set to -1 (0xffffffff) when no controllers are set to that team
//And set to the lowest controller port if any controllers are set to that team
//Therefore, we can use this to get what team the player is on
//By getting a more significant bit, we can return:
//getTeam() as 0 = Tune Squad, 1 = Monstars
//getOpp()  as 0 = Monstars,   1 = Tune Squad
function getTeam() {return dword(0x078f4c)/0x80000000}
function getOpp()  {return dword(0x078f44)/0x80000000}

function teamCheck(t) {return getTeam() == t}

//Checks the pointer for the current ball holder
//If the value is 0xffffffff (unheld), return false
function isBallHeld() {
    return dword(0x09eaf8) < 0xff000000
}

//Pointer, minus the starting byte 0x80, points to the start of the struct of the current ball holder
function ballPointer() {
    return tbyte(0x09eaf8)
}

//Each character stores 5 stats, 2 Pointers, Pushes, Dunks, 3 Pointers, and Rebounds
//These are arrays, and each character's specific entry is listed in character_data > id
//FUN FACT: Some animations break this, for example, Bugs Bunny's Special Slam Dunk will contribute to Wile E. Coyote's dunk amount
//This isn't very useful but I have no idea where else to write that observation down so there you go
function twoPointersMade(c) {return word(0x076d14+2*c)}
function pushesMade(c) {return word(0x07661c+2*c)}
function dunksMade(c) {return word(0x07a01c+2*c)}
function threePointersMade(c) {return word(0x079244+2*c)}
function reboundsMade(c) {return word(0x079144+2*c)}

function difficultyCheck(i) { if (i < 2) {return byte(0x0784c8) >= i }
                                    else {return byte(0x0784c8) == i }}
                                    

//Score locations
score = {
    "Quacked": 0x079ffc,    //Only Tune Squad
    "Game": 0x078a44,       //Add 4 for Monsters
    "Shoot": 0x07859c,      //Add 4 for Monsters      
    "Hijinx": 0x077dd0,     //Add 4 for Monsters,
    "Space": 0x084bd4,      //MINUS 4 for Tune Squad
    "Locker": 0x04f97c      //Tune Squad and Monstars share the same address
}

currentScreen = {
    "Menu": {
        "Launch": 0x00,
        "Copyright": 0x27,
        "Main": 0x01,
        "Options": 0x02,
        "Credits": 0x21,
        "AttractEnd": 0x39,
    },
    "Select": {
        "TeamSelect": 0x03,
        "CharacterSelect": 0x04,
        "Substitution": 0x16,
    },
    "Game": {
        "Quarter1": 0x12,
        "Quarter2": 0x13,
        "Quarter3": 0x1e,
        "Quarter4": 0x1f,
        "QuarterEnd": 0x28,
        "TunesWin": 0x33,
        "TunesLose": 0x31,
        "MonstarsWin": 0x34,
        "MonstarsLose": 0x32,
    },
    "Tournament": {
        "Start": 0x2e,
        "Splash": 0x35,
        "MatchWin": 0x36,
        "Complete": 0x30,
    },
    "Quacked": {
        "Splash": 0x05,
        "MiniGame": 0x11,
        "Results": 0x0e,
    },
    "Shoot": {
        "Splash": 0x10,
        "MiniGame": 0x19,
    },
    "Hijinx": {
        "Splash": 0x1b,
        "MiniGame": 0x23,
    },
    "Space": {
        "Splash": 0x1c,
        "MiniGame": 0x17,
    },
    "Locker": {
        "Splash": 0x2a,
        "MiniGame": 0x24,
        "Results": 0x0c,
    },
    "Essence": {
        "Splash": 0x2c,
        "MiniGame": 0x2f,
        "Results": 0x0d,
    }
}

function Screen() { return dword(0x07982c)}
function isScreen(sC) { return Screen() == sC }
function newScreen(sC) { return prev(!isScreen(sC)) && isScreen(sC) }

//function miniGameComplete() { return dword(0x0791b8) == 1 }

//Since Quarter 1 and 2 and Quarter 3 and 4 are incremental values, I check it in two groups instead of checking for all 4 individually
//Doing this more than or less than thing is a little silly but cuts the alt groups from 4 to 2
function inGame() { return (Screen() >= currentScreen["Game"]["Quarter1"] && Screen() <= currentScreen["Game"]["Quarter2"]) ||
                           (Screen() >= currentScreen["Game"]["Quarter3"] && Screen() <= currentScreen["Game"]["Quarter4"])}

tournament_data = {
    0: {
        "name": "It's Time to Slam Now",
        "pts": 5,
        "dif": "Easy difficulty or higher."
        },
    1: {
        "name": "A Real Jam Goin' Down",
        "pts": 10,
        "dif": "Medium difficulty or higher."
        },
    2: {
        "name": "Welcome to the Space Jam",
        "pts": 25,
        "dif": "Hard difficulty."
        }
}


character_data = {
    0: {
        "char": "Bugs Bunny",
        "id": 0x00,
        "mvp_name": "The Doctor of Delight",
        "mvp_text": 0x53475542,
        "team": 0,
        "dunk_name": "Hare Jordan",
        "dunks": {
            0: 0x0083
        }
    },
    1: {
        "char": "Wile E. Coyote",
        "id": 0x01,
        "mvp_name": "The Hoopis Caninus",
        "mvp_text": 0x454c4957,
        "team": 0,
        "dunk_name": "Future Lawsuit Material",
        "dunks": {
            0: 0x0081,
            1: 0x0083
        }
    },
    2: {
        "char": "Elmer Fudd",
        "id": 0x02,
        "mvp_name": "The Nimrod of the Nets",
        "mvp_text": 0x454d4c45,
        "team": 0,
        "dunk_name": "Dunk Season",
        "dunks": {
            0: 0x0081,
            1: 0x0083
        }
    },
    3: {
        "char": "Daffy Duck",
        "id": 0x03,
        "mvp_name": "The Quackster of the Court",
        "mvp_text": 0x46464144,
        "team": 0,
        "dunk_name": "Let’s All Laugh at the Duck",
        "dunks": {
            0: 0x0081,
            1: 0x0083
        }
    },
    4: {
        "char": "Yosemite Sam",
        "id": 0x04,
        "mvp_name": "The Six Point Shooter",
        "mvp_text": 0x45534f59,
        "team": 0,
        "dunk_name": "Yosemite 25:17",
        "dunks": {
            0: 0x0081,
            1: 0x0083
        }
    },
    5: {
        "char": "Foghorn Leghorn",
        "id": 0x05,
        "mvp_name": "The Declarer of Dunks",
        "mvp_text": 0x48474f46,
        "team": 0,
        "dunk_name": "Original Recipe or Extra Crispy",
        "dunks": {
            0: 0x0083
        }
    },
    6: {
        "char": "Lola Bunny",
        "id": 0x06,
        "mvp_name": "The Heartthrob of the Hoops",
        "mvp_text": 0x414c4f4c,
        "team": 0,
        "dunk_name": "Don't Ever Call Me 'Doll'",
        "dunks": {
            0: 0x0081,
            1: 0x0083
        }
    },
    7: {
        "char": "Porky Pig",
        "id": 0x07,
        "mvp_name": "The Master of the Stutter Step",
        "mvp_text": 0x4b524f50,
        "team": 0,
        "dunk_name": "The Day the Court Blew Up",
        "dunks": {
            0: 0x0081
        }
    },
    8: {
        "char": "Pepe Le Pew",
        "id": 0x08,
        "mvp_name": "The Power Forward Predator",
        "mvp_text": 0x45504550,
        "team": 0,
        "dunk_name": "Mwah! Two Points!",
        "dunks": {
            0: 0x0083
        }
    },
    9: {
        "char": "Sylvester",
        "id": 0x09,
        "mvp_name": "The Half-Court House Cat",
        "mvp_text": 0x564c5953,
        "team": 0,
        "dunk_name": "Feed You? Feed Me!",
        "dunks": {
            0: 0x0081,
            1: 0x0083
        }
    },
    10: {
        "char": "Tasmanian Devil",
        "id": 0x0a,
        "mvp_name": "The Wonder from Down Under",
        "mvp_text": 0x005a4154,
        "team": 0,
        "dunk_name": "Lemony Fresh",
        "dunks": {
            0: 0x0083
        }
    },
    11: {
        "char": "Michael Jordan",
        "id": 0x0e,
        "mvp_name": "His Royal Airness",
        "mvp_text": 0x4843494d,
        "team": 0,
        "dunk_name": "The Arm Was Long Enough",
        "dunks": {
            0: 0x0081,
        }
    },
    12: {
        "char": "Bang",
        "id": 0x0f,
        "mvp_name": "The Big Bang",
        "mvp_text": 0x474e4142,
        "team": 1
    },
    13: {
        "char": "Bupkus",
        "id": 0x10,
        "mvp_name": "The Grandmama Slamma",
        "mvp_text": 0x4b505542,
        "team": 1
    },
    14: {
        "char": "Blanko",
        "id": 0x11,
        "mvp_name": "The Stormin' Moron",
        "mvp_text": 0x4e414c42,
        "team": 1
    },
    15: {
        "char": "Pound",
        "id": 0x12,
        "mvp_name": "The Round Mound of Pound",
        "mvp_text": 0x4e554f50,
        "team": 1
    },
    16: {
        "char": "Nawt",
        "id": 0x13,
        "mvp_name": "The Monstar Mugger",
        "mvp_text": 0x5457414e,
        "team": 1
    }
}

function getScore(g, t) {
    return dword(score[g]+t*4)
}

function justScored(t) {
    return getScore("Game", t) > prev(getScore("Game", t))
}

function justScored3Point(t) {
    return getScore("Game", t) == prev(getScore("Game", t))+3
}

function didUserWin(g) {
    w = (getScore(g, 0) - getScore(g, 1))/0x80000000
    return w == getTeam()
}

//Since Space Race is a 'first to fill the meter' mini-game, the Win state just needs to check the one value
function didUserWinSpace() {
    return dword(score["Space"]-(getTeam()*4)) == 0x0004afff
}

function didOppWinSpace() {
    return dword(score["Space"]-(getOpp()*4)) == 0x0004afff
}

//If the opponents meter is empty, the user didn't explode once
function userExploded() {
    return dword(score["Space"]-(getOpp()*4)) != 0x00000000
}

function CharlesBite() { return dword(0x086ad4) == 1}
function QuackedTimer(t) { return dword(0x086bc0) == t}
function QuackedTimeRemaining() { return dword(0x0870bc)}
function QuackedStarted() { return dword(0x0870cc) == 1}
function QuackedTimeCounter() { return prev(QuackedTimeRemaining()) > QuackedTimeRemaining()}

function HijinxLightLeft()    { return prev(dword(0x078f3c)) == 0 && dword(0x078f3c) == 1}
function HijinxUserHitLeft()  { return getTeam() == dword(0x187180)}
function HijinxLightRight()   { return prev(dword(0x079704)) == 0 && dword(0x079704) == 1}
function HijinxUserHitRight() { return getTeam() == dword(0x1871a0)}

function SpaceRaceStarted() {
    return dword(0x0847a0) == 1
}

function SpaceRaceEndAnim() {
    return dword(0x084860) != 0
}

function SpaceRaceOver() {
    return SpaceRaceEndAnim() && prev(dword(0x0846a4)) != 1 && dword(0x0846a4) == 1
}


function LockerOpened() { return prev(dword(0x08f5e0)) == 0 && dword(0x08f5e0) == 1 }
function LockerContents() { return dword(0x08f5dc) }

function CharacterMVP(c) {
    return prev(dword(0x099594) == 0) && dword(0x099594) == c
}

function inGameTimer() {return dword(0x079da4)}
function shotclockTimer() {return dword(0x07b898)}

function ballChangePossession() {return shotclockTimer() > prev(shotclockTimer())}

function playerSubbed() { return prev(dword(0x099724)) == 0 && dword(0x099724) == 1 }

function getTeamCharacter(t, p) {
    return byte(0x0785c8+p+t*6)
}

function tripleDoubleCheck(t) { 

    tb = [0,1,2]
    
    for i in range(0, 2, 1) {
        tb[i] = pushesMade(getTeamCharacter(t, i))   >= 10 &&
                reboundsMade(getTeamCharacter(t, i)) >= 10 &&
                dunksMade(getTeamCharacter(t, i))    >= 10
    }

return tb[0] || tb[1] || tb[2]

}

function endGame() {
    return prev(dword(0x099548) == 0) && dword(0x099548) == 0x20444e41
}

function CharacterDunks(a, c) {
    if (length(a) == 2) {
        return c >= a[0] && c <= a[1]
    } else {
        return c == a[0]
    }
}


for i in range(0, 2, 1) {
    t = tournament_data[i]
    achievement(
        title = t["name"], points = t["pts"], type = "win_condition", id = 662764+i,
        description = format("Win the Intergalatic Tournament on {0}", t["dif"]),
        trigger = cheatsOff() && singlePlayer() &&
                  isScreen(currentScreen["Tournament"]["Complete"]) &&
                  difficultyCheck(i) && finishedLoading()
    )
}

for i in range(0, 16, 1) {
    c = character_data[i]
    achievement(
        title = c["mvp_name"], points = 5, id = 662767+i,
        description = format("Win a game with {0} as the MVP.", c["char"]),
        trigger = cheatsOff() && singlePlayer() && teamCheck(c["team"]) &&
                  didUserWin("Game") &&
                  isScreen(currentScreen["Game"]["QuarterEnd"]) &&
                  CharacterMVP(c["mvp_text"])
    )
}

achievement(
    title = "I Washed Them After Every Game!", points = 5, id = 662784,
    description = "Get all the items in Daffy's Quacked Caper.",
    trigger = cheatsOff() && singlePlayer() && teamCheck(0) &&
              dword(score["Quacked"]) == 0x01010106 &&
              isScreen(currentScreen["Quacked"]["Results"]) &&
              finishedLoading()
)

achievement(
    title = "His Barkley's Worse than His Bite", points = 10, id = 662785,
    description = "Get all the items in Daffy's Quacked Caper without getting caught by Charles.",
    trigger = cheatsOff() && singlePlayer() && teamCheck(0) &&
              once(isScreen(currentScreen["Quacked"]["Splash"])) && never(CharlesBite()) &&
              never(isScreen(currentScreen["Menu"]["Main"])) &&
              
              trigger_when(dword(score["Quacked"]) == 0x01010106 && 
                           isScreen(currentScreen["Quacked"]["Results"]) &&
                           finishedLoading())
)


achievement(
    title = "A Quick Trip to 3-D Land", points = 10, id = 662786,
    description = "Get all the items in Daffy's Quacked Caper in under 30 seconds.",
    trigger = cheatsOff() && singlePlayer() && teamCheck(0) &&
              once(isScreen(currentScreen["Quacked"]["Splash"])) && never(QuackedTimeRemaining() < 0x038a) &&
              never(isScreen(currentScreen["Menu"]["Main"])) &&
              never(dword(score["Quacked"]) != 0x01010106 && isScreen(currentScreen["Quacked"]["Results"])) &&
              trigger_when(dword(score["Quacked"]) == 0x01010106 && 
                           isScreen(currentScreen["Quacked"]["Results"]) &&
                           finishedLoading())
)

achievement(
    title = "Three-Point One All in Your Face", points = 5, id = 662787,
    description = "Defeat your opponent in Shoot Out!",
    trigger = cheatsOff() && singlePlayer() &&
              isScreen(currentScreen["Game"]["QuarterEnd"]) &&
              prior(isScreen(currentScreen["Shoot"]["MiniGame"])) &&
              finishedLoading() &&
              didUserWin("Shoot")
)

achievement(
    title = "A Decisive Dom Ball Bonus", points = 5, id = 662788,
    description = "Score 40 Points in a single basket in Shoot Out!",
    trigger = cheatsOff() && singlePlayer() &&
              isScreen(currentScreen["Shoot"]["MiniGame"]) &&
              getScore("Shoot", getTeam()) == prev(getScore("Shoot", getTeam()) + 40)
)

achievement(
    title = "The Schlesinger Slinger", points = 10, id = 662789,
    description = "Defeat your opponent and score over 150 points in Shoot Out!",
    trigger = cheatsOff() && singlePlayer() &&
              isScreen(currentScreen["Game"]["QuarterEnd"]) &&
              prior(isScreen(currentScreen["Shoot"]["MiniGame"])) &&
              finishedLoading() &&
              didUserWin("Shoot") && getScore("Shoot", getTeam()) >= 150
)

achievement(
    title = "Make Sure You Don’t Hurt Nobody", points = 5, id = 662790,
    description = "Defeat your opponent in Hall of Hijinx.",
    trigger = cheatsOff() && singlePlayer() &&
              isScreen(currentScreen["Game"]["QuarterEnd"]) &&
              prior(isScreen(currentScreen["Hijinx"]["MiniGame"])) &&
              finishedLoading() &&
              didUserWin("Hijinx")
)

achievement(
    title = "Needs a Little Spit Shine", points = 1, id = 662791,
    description = "Damage both floodlights while playing Hall of Hijinx.",
    trigger = cheatsOff() && singlePlayer() && 
              once(isScreen(currentScreen["Hijinx"]["Splash"])) &&
              never(isScreen(currentScreen["Menu"]["Main"])) &&
              trigger_when(isScreen(currentScreen["Hijinx"]["MiniGame"]) &&
                           measured(tally(2, HijinxLightLeft()  && HijinxUserHitLeft(),
                                             HijinxLightRight() && HijinxUserHitRight())))
)

achievement(
    title = "The Looney Lineup Launcher", points = 10, id = 662792,
    description = "Defeat your opponent and score over 400 points in Hall of Hijinx.",
    trigger = cheatsOff() && singlePlayer() &&
              isScreen(currentScreen["Game"]["QuarterEnd"]) &&
              prior(isScreen(currentScreen["Hijinx"]["MiniGame"])) &&
              finishedLoading() &&
              didUserWin("Hijinx") && getScore("Hijinx", getTeam()) >= 400
)

achievement(
    title = "Shake It, Quake It, Space Kaboom", points = 5, id = 662793,
    description = "Defeat your opponent in Space Race.",
    trigger = cheatsOff() && singlePlayer() &&
              isScreen(currentScreen["Space"]["MiniGame"]) &&
              SpaceRaceOver() && didUserWinSpace()
)

achievement(
    title = "An Aversion to ACME Antics", points = 10, id = 662794,
    description = "Defeat your opponent without exploding in Space Race.",
    trigger = cheatsOff() && singlePlayer() &&
              once(isScreen(currentScreen["Space"]["Splash"])) &&
              never(isScreen(currentScreen["Menu"]["Main"])) &&
              never(SpaceRaceStarted() && userExploded()) &&
              
              trigger_when(isScreen(currentScreen["Space"]["MiniGame"]) &&
                           SpaceRaceOver() && didUserWinSpace())
)

achievement(
    title = "Moron Mountain Fast Lane", points = 10, id = 662795,
    description = "Defeat your opponent in Space Race in under 2 minutes.",
    trigger = cheatsOff() && singlePlayer() &&
              once(isScreen(currentScreen["Space"]["Splash"])) &&
              never(isScreen(currentScreen["Menu"]["Main"])) &&
              never(didOppWinSpace()) &&
              never((isLoading() && SpaceRaceEndAnim())) &&
              never(tally(120*60, SpaceRaceStarted() && GameTimer() && !SpaceRaceEndAnim())) &&
              trigger_when(isScreen(currentScreen["Space"]["MiniGame"]) &&
                                    SpaceRaceOver() && didUserWinSpace())
)

achievement(
    title = "Didn't Teach This in Health Class", points = 10, id = 662796,
    description = "Find all 10 Secret Stuff bottles in Half Time Locker Room Rumpus.",
    trigger = cheatsOff() && singlePlayer() && teamCheck(0) &&
              dword(score["Locker"]) == 0x0a &&
              isScreen(currentScreen["Locker"]["Results"]) &&
              finishedLoading()
)

achievement(
    title = "Hello, My Halftime Gal!", points = 1, id = 662797,
    description = "Find Michigan J. Frog in Half Time Locker Room Rumpus.",
    trigger = cheatsOff() && singlePlayer() && teamCheck(0) &&
              isScreen(currentScreen["Locker"]["MiniGame"]) &&
              LockerOpened() && LockerContents() == 0x46
)

achievement(
    title = "I Got It! I Got His Talent!", points = 5, id = 662798,
    description = "Steal 17 points of talent during Essence Locker Room.",
    trigger = cheatsOff() && singlePlayer() && teamCheck(1) &&
              dword(score["Locker"]) == 0x11 &&
              isScreen(currentScreen["Essence"]["Results"]) &&
              finishedLoading()
)

achievement(
    title = "Perhaps I Could Be of Some Assistance?", points = 1, id = 662799,
    description = "Swap someone out in the last quarter.",
    trigger = cheatsOff() && singlePlayer() && !isLoading() &&
    
              never(isScreen(currentScreen["Menu"]["Main"])) &&
              never(isScreen(currentScreen["Game"]["Quarter4"])) &&
              
              once(isScreen(currentScreen["Game"]["Quarter3"])) &&
                   isScreen(currentScreen["Select"]["Substitution"]) && playerSubbed()
)

achievement(
    title = "The Ultimate Game", points = 10, id = 662800,
    description = "Score over 100 points in one game.",
    trigger = cheatsOff() && singlePlayer() && inGame() &&
              getScore("Game", getTeam()) > 100 && justScored(getTeam())
)

achievement(
    title = "Our Star Attraction", points = 10, id = 662801,
    description = "Win a game while getting 10 Pushes, 10 Rebounds, and 10 Dunks with a single character.",
    trigger = cheatsOff() && singlePlayer() &&
              tripleDoubleCheck(getTeam()) &&
              trigger_when(didUserWin("Game") && isScreen(currentScreen["Game"]["QuarterEnd"]) && endGame())
)

achievement(
    title = "Kinda One-Sided Isn't It?", points = 25, id = 662802,
    description = "Lead by 30 or more points as the Monstars.",
    trigger = cheatsOff() && singlePlayer() && teamCheck(1) && inGame() &&
              getScore("Game", 1) >= getScore("Game", 0)+30 && justScored(1)
)

achievement(
    title = "That's Not All, Folks!", points = 3, id = 662803,
    description = "Score a 3-point buzzer-beater.",
    trigger = cheatsOff() && singlePlayer() && inGame() &&
              inGameTimer() == 0 && justScored3Point(getTeam())
)

for i in range(0, 11, 1) {
    c = character_data[i]
    achievement(
        title = c["dunk_name"], points = 2, id = 662804+i,
        description = format("Perform {0}'s Special Slam Dunk.", c["char"]),
        trigger = cheatsOff() && singlePlayer() && teamCheck(0) &&
                  never(isLoading()) &&
                  never(word(ballPointer()) >= 0x0f) &&
                  once(word(ballPointer()) == c["id"] && CharacterDunks(c["dunks"], word(ballPointer()+92))) &&
                  prev(getScore("Game", c["team"])) < getScore("Game", c["team"])
    )
}


leaderboard(
    title = "Find Uniform - Time Trial", id = 182020,
    description = "Complete Daffy's Quacked Caper as fast as possible.",
    start = cheatsOff() && singlePlayer() && newScreen(currentScreen["Quacked"]["Splash"]),
    submit = isScreen(currentScreen["Quacked"]["Results"]) && finishedLoading(),
    cancel = newScreen(currentScreen["Menu"]["Main"]) ||
             (isScreen(currentScreen["Quacked"]["Results"]) && dword(score["Quacked"]) != 0x01010106),
    value = measured(tally(0, QuackedTimeCounter(), QuackedTimeCounter(), tally(10, QuackedTimeCounter())),
                     when = once(QuackedStarted() && QuackedTimeCounter())),
    format= "FRAMES"
)

leaderboard(
    title = "Shoot Out - High Score", id = 182021,
    description = "Get the highest score you can in Shoot Out!",
    start = cheatsOff() && singlePlayer() && newScreen(currentScreen["Shoot"]["Splash"]),
    submit = isScreen(currentScreen["Game"]["QuarterEnd"]) && finishedLoading(),
    cancel = newScreen(currentScreen["Menu"]["Main"]),
    value = getScore("Shoot", getTeam())
)

leaderboard(
    title = "Hall of Hijinx - High Score", id = 182022,
    description = "Get the highest score you can in Hall of Hijinx.",
    start = cheatsOff() && singlePlayer() && newScreen(currentScreen["Hijinx"]["Splash"]),
    submit = isScreen(currentScreen["Game"]["QuarterEnd"]) && finishedLoading(),
    cancel = newScreen(currentScreen["Menu"]["Main"]),
    value = getScore("Hijinx", getTeam())
)

leaderboard(
    title = "Space Race - Time Trial", id = 182023,
    description = "Win Space Race as fast as possible.",
    start = cheatsOff() && singlePlayer() && newScreen(currentScreen["Space"]["Splash"]),
    submit = SpaceRaceOver() && didUserWinSpace(),
    cancel = didOppWinSpace() || (isLoading() && SpaceRaceEndAnim()),
    value = measured(tally(0, GameTimer() && SpaceRaceStarted() && !SpaceRaceEndAnim())),
    format= "FRAMES"
)