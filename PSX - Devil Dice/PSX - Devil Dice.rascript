// Devil Dice
// #ID = 10924

//Load Protection checks if the game is fully loaded (0x139F20) and then waits 5 frames to ensure the load has processed
//Prevents users from loading a save with the Gallery already unlocked and triggering those achievements
function gameStarted() { return never(byte(0x139f24) != 77) }

//Checks if the user is in any menu, 0 = Yes, 106 = No
function inMenu() { return byte(0x19e594) == 0 }

//Gallery unlocks, 15 in total, 32 bits each (for some reason), 0 = Locked, 1 = Unlocked
function galleryUnlock(x) => prev(dword(0x130CD8+x*4)) == 0 && dword(0x130CD8+x*4) == 1

//gameModeDelta is the in game timer, counts up or down depending on the mode
//Check if user is in a certain game mode; 0 = Trial (Also Main Menu), 1 = Battle, 2 = Wars, 3 = Puzzle
function gameModeDelta() => dword(0x199EA4) != prev(dword(0x199EA4))
function inGameMode(x) => byte(0x199EA0) == x

//gameModeReset value increments on reset, also used in Puzzle Mode for current level
function gameModeReset() { return dword(0x199ea8) != prev(dword(0x199ea8)) }

//PuzzleModeReset instead checks if the in game timr is set to 0
function puzzleModeReset() { return dword(0x199EA4) == 0 }

//What was the recommended die face used to complete the current puzzle
function puzzleRecommended() { return dword(word(0x1AE6AA) * 4 + 0x17E5DC)}

//What is the current puzzle
function puzzleCurrent() => dword(0x199ea8)

//For many moves the user has left for the current puzzle
//Outside of Puzzle mode, how many moves the user has made (does not reset between games)
function movesAm() => dword(0x17e5f8)

function diceAm() => dword(0x199eb8) //The amount of dice on screen
function vanishedAm() => dword(0x17e5dc) //The amount of dice that have been vanished in the current game
function vanishingAm() => dword(0x140f10) //The amount of dice that are currently vanishing
function dCollectPerFace(x) => dword(0x17e5dc+x*4) //The amount of dice that have been vanished per face, where x is the die face, i.e. x = 1 is the number of 1's vanished

function trialType(x) { return dword(0x199efc) == x } //0 = Endless Trial, 1 = Time Limited, 2 = Exhibition (2 Player)
function TrialScore(x) { return dword(0x17e504)+dword(0x1ad71c) >= x } //Current Trial Score, also adds the most recent chain, this allows for a more satisfying unlock moment
function HighestChain(x) { return dword(0x17e600) >= x } //Highest Chain in the current game
function MaxChainScore(x) { return dword(0x17e604) >= x } //Highest MCS in the current game
function CurrentChainScore() => dword(0x17e608) //Current Chain Score
function CurrentChainReset() { return dword(0x17e608) == 0 } //True when there isn't a chain currently going
function TrialLevel(x) { return dword(0x199eac) == x } //Level of difficulty in Trail mode

//Checks if Trial mode is currently playing the 'death' animation
//Note: This only works for Endless and Time Limited, but since there are no Exhibition achievements that's fine
//This variable is the last frame Player 2 animated on, for whatever reason, this 0's out on the death animation when playing solo (I assume to prevent the player 2 model appearing during the death animation)
function TrialEnd() { return (dword(0x180654) == 0) }

//Checks if the Trial mode results screen appears
//This variable is the last frame Player 1 animated on
//Combined with the above check, this variable stops updated when the death animation ends
//This convulted way to detect the results screen is because the user can skip the death animation, which causes other ways to detect this screen to break
function TrialResults() {return TrialEnd() && prev(dword(0x17e458)) == dword(0x17e458)}

//Checks if stars are on the screen
//The game uses spinning stars throughout various screens, this function checks if they were not on screen the previous frame, but are on the current frame
//This is used to detect the Wars Results screen, as the results screen uses the starstorm effect
function starsOnScreen() { return prev(dword(0x1a2aa4)) == 0x2c78c0c0 && dword(0x1a2aa4) == 0x2c808080}

//Checks if a die just got vanished
function dieVanish() { return vanishedAm() != prev(vanishedAm())}
//If a die just got vanished, this function checks if it was the last die on screen, returns true if so
function puzzleCompleted() { return (dieVanish() && vanishedAm() == prev(diceAm()-vanishingAm()+vanishedAm())) }
//Because the above function figures out the puzzle screen is completed before the game does, this function waits a frame so the rest of the logic can function properly
function puzzleCompletedDelay() { return (once(once(puzzleCompleted()) &&
                                               once(repeated(2,always_true())))) }
//Random puzzles only ever have 6 dice, so figuring out if a random puzzle has been completed is a lot easier
function rPuzzleCompleted() { return (prev(vanishedAm()) < 6 && vanishedAm() == 6) }

function getLevel() => dword(0x199eac)
function getScore() => dword(0x17e504)
function getChain() => dword(0x17e600)
function getMCS()   => dword(0x17e604)

function AquiSlot(x) { return dword(0x17e5d4+(x-1)*0x21FC)} //Gets the player information for slot x, game supports 5 players via multitap
function battleVSCPU(x) { return AquiSlot(x) > 0 } //If the above variable 0, then a player is controlling them, anything else is CPU difficulty
function battleDiceAm(x) { return dword(0x17e5dc) == x } //How many slots the user has to fill to win a battle game.
function battleSlot(x) { return dword(0x17e5dc+x*4) } //What value is in each battle slot, 6 slots total

function battleWins() => dword(0x17e5fc)
function battleWon() { return battleWins() > prev(battleWins())}

function warsMultiplayer() { return (!battleVSCPU(2) || !battleVSCPU(3) || !battleVSCPU(4) || !battleVSCPU(5)) } //Makes sure the wars game is in single player
             
function warsBestOf() => dword(0x199fc4)
function warsWins() => dword(0x17e5fc)

function aquiHealth(x) { return dword(0x17E500+(x-1)*0x21FC)} //How much health the player in player slot x has
function aquiDead(x) { return aquiHealth(x) == 0 } //0 means they're dead
function aquiDeadBattle(x) { return prev(aquiHealth(x)) == 99 && aquiHealth(x) == 0} //In battle mode, the only way to die is being crushed, instantly killing the player
function aquiFloor() { return dword(0x17e5d8) > 65536 } //Returns true if the user is on the floor, false if they're on a die

//What die type is being used, 5 = Normal; 7 = Ice; 8 = Stone
function battleDiceType(x) { return dword(0x199f44) == x }
function warsDiceType(x) { return dword(0x199fa8) == x }

//Get Puzzle mode stars
//If the variable is negative, i.e. 0xffffffff, then it's a star
//Add one to starAm for every variable that's mngative
function getStarAm() {

    starAm = 0
    for i in range (0,99) {
        starAm = starAm + dword(0x17dfa0+i*4)/0x80000000
    }

    return starAm
}

//Did the user just get a star
function starGet(x) { 
    return prev(getStarAm()) == (x-1) && measured(getStarAm() == x)
}

//Random puzzles are stored as 2 bits, if either are true, the puzzle was cleared
//Uses AND and XOR to make an OR function
//Why isn't there an OR function????????
function pCleared(L,U) {
    return (L ^ U) + (L & U)
}

//Takes the 2 bits for random puzzles and figures out the number of stars they got
//0b10 is one star and 0b11 is two stars
function pStars(L,U) {
    return U + (L & U)
}

//Checks how many random puzzles the user has cleared
function rPuzzleCleared() {

    rPuzzle = 0
    
    for i in range (0, 249) {
        for j in range (0, 7, 2) {
        rPuzzle = rPuzzle  + pCleared(bit(j,0x17e130+i), bit(j+1,0x17e130+i))
        }
    }
    
    return rPuzzle 
}

//Checks how many stars the user has in the random puzzles 
function rPuzzleStars() {

    rPuzzle = 0
    
    for i in range (0, 249) {
        for j in range (0, 7, 2) {
        rPuzzle  = rPuzzle  + pStars(bit(j,0x17e130+i), bit(j+1,0x17e130+i))
        }
    }
    
    return rPuzzle
}

//Since using 4000+ lines to figure out if the user completed a random puzzle is a 'bad idea', we instead cheat
//Add each 32-bit chunk of the random puzzle storage together and subtract the previous frame's value
//If the result is different, one of the puzzles was completed (or at least updated but I can't be picky)
function newRandomCompleted() {
    
    nRandom = 0
    
    for i in range (0, 62) {
        nRandom = nRandom + prev(dword(0x17e130+i*4)) - dword(0x17e130+i*4)
    }
    
    return nRandom != 0
}

function randomComplete(x) {
    return measured(rPuzzleCleared() == x)
}


achievement(
    title = "Ready to Roll!", points = 2, type = "progression", id = 639199,
    description = "Unlock Gallery Picture 1 by completing Puzzle Mode levels 1-10.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(3) && galleryUnlock(1)
)

achievement(
    title = "Diced to Meet You!", points = 3, type = "progression", id = 639200,
    description = "Unlock Gallery Picture 2 by completing Puzzle Mode levels 11-20.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(3) && galleryUnlock(2)
)

achievement(
    title = "Dice Crackers", points = 5, type = "progression", id = 639201,
    description = "Unlock Gallery Picture 3 by completing Puzzle Mode levels 21-30.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(3) && galleryUnlock(3)
)

achievement(
    title = "Dice Cream Cones", points = 5, type = "progression", id = 639202,
    description = "Unlock Gallery Picture 4 by completing Puzzle Mode levels 31-40.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(3) && galleryUnlock(4)
)

achievement(
    title = "No Dice!", points = 5, type = "progression", id = 639203,
    description = "Unlock Gallery Picture 5 by completing Puzzle Mode levels 41-50.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(3) && galleryUnlock(5)
)

achievement(
    title = "Best Thing Since Diced Bread", points = 5, type = "progression", id = 639204,
    description = "Unlock Gallery Picture 6 by completing Puzzle Mode levels 51-60.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(3) && galleryUnlock(6)
)

achievement(
    title = "Die-p Blue Sea", points = 10, type = "progression", id = 639205,
    description = "Unlock Gallery Picture 7 by completing Puzzle Mode levels 61-70.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(3) && galleryUnlock(7)
)

achievement(
    title = "Extra Cutie Exciting Game XI", points = 10, type = "progression", id = 639206,
    description = "Unlock Gallery Picture 8 by completing Puzzle Mode levels 71-80.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(3) && galleryUnlock(8)
)

achievement(
    title = "Polyn Hedral", points = 10, type = "progression", id = 639207,
    description = "Unlock Gallery Picture 9 by completing Puzzle Mode levels 81-90.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(3) && galleryUnlock(9)
)

achievement(
    title = "Alea Iacta Est!", points = 10, type = "progression", id = 639208,
    description = "Unlock Gallery Picture 10 by completing Puzzle Mode levels 91-100.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(3) && galleryUnlock(10)
)

achievement(
    title = "Snake Eyes in the Grass", points = 5, type = "progression", id = 639209,
    description = "Unlock Gallery Picture 11 by beating the Endless Trial Mode High Score of 10,000.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(0) && galleryUnlock(11)
)

achievement(
    title = "Incandicence", points = 10, type = "progression", id = 639210,
    description = "Unlock Gallery Picture 12 by reaching level 31 or higher in Endless Trial Mode.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(0) && galleryUnlock(12)
)

achievement(
    title = "No Dice Beach", points = 10, type = "progression", id = 639211,
    description = "Unlock Gallery Picture 13 by beating the Time Limited Trial Mode High Score of 4,210.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(0) && galleryUnlock(13)
)

achievement(
    title = "XIlent Hill", points = 5, type = "progression", id = 639212,
    description = "Unlock Gallery Picture 14 by getting a Chain Size of 21 or higher in Endless or Time Limited Trial Mode.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(0) && galleryUnlock(14)
)

achievement(
    title = "Devilish Beauty", points = 10, type = "progression", id = 639213,
    description = "Unlock Gallery Picture 15 by getting a Maximum Chain Score of 251 or higher in Endless or Time Limited Trial Mode.",
    trigger = gameStarted() && never(inMenu()) && inGameMode(0) && galleryUnlock(15)
)

achievement(
    title = "Lonely Dice Rolling Star", points = 2, id = 639214,
    description = "Earn a star in Puzzle Mode by completing any level with steps remaining.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(3) &&
              puzzleCurrent() < 256 &&
              puzzleCompleted() && movesAm() > 0
)

achievement(
    title = "Dice-iopeia", points = 3, id = 639215,
    description = "Earn 5 stars in Puzzle Mode.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(3) && starGet(5)
)

achievement(
    title = "Aqui-la", points = 5, id = 639216,
    description = "Earn 10 stars in Puzzle Mode.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(3) && starGet(10)
)

achievement(
    title = "UrXI Minor", points = 5, id = 639217,
    description = "Earn 15 stars in Puzzle Mode.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(3) && starGet(15)
)

achievement(
    title = "Co-roll-a Borealis", points = 10, id = 639218,
    description = "Earn 20 stars in Puzzle Mode.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(3) && starGet(20)
)

achievement(
    title = "Canes VenatiXI", points = 10, id = 639219,
    description = "Earn 25 stars in Puzzle Mode.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(3) && starGet(25)
)

achievement(
    title = "UrXI Major", points = 25, id = 639220,
    description = "Earn 30 stars in Puzzle Mode.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(3) && starGet(30)
)

achievement(
    title = "Constellation Consolation", points = 5, id = 639221,
    description = "Complete a Puzzle Mode level with no steps remaining without following the hint.",
    trigger = gameStarted() && never(puzzleModeReset()) && never(inMenu()) &&
              inGameMode(3) &&
              puzzleCurrent() < 256 &&
              once(once(vanishedAm() > 0) &&
                   once(puzzleRecommended() == 0)) &&
              once(puzzleCompleted() && movesAm() == 0)
)

achievement(
    title = "The Journey of a Thousand Puzzles", points = 5, id = 639222,
    description = "Complete your first Random Puzzle in Puzzle Mode.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(3) &&
              puzzleCurrent() > 256 &&
              rPuzzleCompleted()
)

achievement(
    title = "The Myth of XIsyphus", points = 5, id = 639223,
    description = "Complete 10 Random Puzzles in Puzzle Mode.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(3) &&
              puzzleCurrent() > 256 &&
              newRandomCompleted() && randomComplete(10)
)

achievement(
    title = "Six Appeal", points = 5, id = 639224,
    description = "Get a star on a Random Puzzle in Puzzle Mode by vanishing six Sixes.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(3) &&
              puzzleCurrent() > 256 &&
              dCollectPerFace(6) > 0 && puzzleCompleted()
)

achievement(
    title = "On the Double", points = 5, id = 639225,
    description = "Get 2 stars on a Random Puzzle in Puzzle Mode by vanishing six Sixes with 5+ steps remaining.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(3) &&
              puzzleCurrent() > 256 &&
              dCollectPerFace(6) > 0 && movesAm() >= 5 && puzzleCompleted()
)
achievement(
    title = "BBBombastic Devil", points = 10, id = 639226,
    description = "Complete an Endless Trial Mode game with a DD Value of BBB.",
    trigger = gameStarted() && never(inMenu()) &&
              never(!trialType(0)) &&
              inGameMode(0) &&
              once(TrialScore(10000)) && HighestChain(10) && MaxChainScore(250) &&
              trigger_when(TrialResults())
)

achievement(
    title = "AAAmazing Devil", points = 25, id = 639227,
    description = "Complete an Endless Trial Mode game with a DD Value of AAA.",
    trigger = gameStarted() && never(inMenu()) &&
              never(!trialType(0)) &&
              inGameMode(0) &&
              once(TrialScore(50000)) && HighestChain(30) && MaxChainScore(500) &&
              trigger_when(TrialResults())
)

achievement(
    title = "Xtra High Score", points = 10, id = 639228,
    description = "Complete an Endless Trial Mode game with a score of 100,000 or higher.",
    trigger = gameStarted() && never(inMenu()) &&
              never(!trialType(0)) &&
              inGameMode(0) &&
              once(TrialScore(100000)) &&
              trigger_when(TrialResults())
)

achievement(
    title = "Xtra Long Chain Size", points = 10, id = 639229,
    description = "Complete an Endless Trial Mode game with a Chain Size of 50 or higher.",
    trigger = gameStarted() && never(inMenu()) &&
              never(!trialType(0)) &&
              inGameMode(0) &&
              HighestChain(50) &&
              trigger_when(TrialResults())
)

achievement(
    title = "Xtra Large Chain Score", points = 25, id = 639230,
    description = "Complete an Endless Trial Mode game with a Maximum Chain Score of 3,000 or higher.",
    trigger = gameStarted() && never(inMenu()) &&
              never(!trialType(0)) &&
              inGameMode(0) &&
              MaxChainScore(3000) &&
              trigger_when(TrialResults())
)

achievement(
    title = "XXXtraordinary Devil", points = 50, id = 639231,
    description = "Complete an Endless Trial Mode game with a DD Value of XXX.",
    trigger = gameStarted() && never(inMenu()) &&
              never(!trialType(0)) &&
              inGameMode(0) &&
              once(TrialScore(100000)) && HighestChain(50) && MaxChainScore(3000) &&
              trigger_when(TrialResults())
)

achievement(
    title = "High Roller", points = 10, id = 639232,
    description = "Win a 3v3 Battle Mode game vs. COM by collecting the 4, 5, and 6 faces.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(1) &&
              battleVSCPU(2) &&
              battleDiceAm(3) &&
              (battleSlot(1) + battleSlot(2) + battleSlot(3) == 15) &&
              battleWon()
              
)

achievement(
    title = "Die!", points = 5, id = 639233,
    description = "Win a Battle Mode game vs. COM by crushing your opponent with a Stone Die.",
    trigger = gameStarted()&& never(inMenu()) &&
              inGameMode(1) &&
              battleVSCPU(2) &&
              battleDiceType(8) &&
              aquiDead(2) &&
              battleWon()
)

achievement(
    title = "Die-XIsive Victory", points = 10, id = 639234,
    description = "Win a 6v6 Battle Mode game vs. COM by collecting every die face.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(1) &&
              battleVSCPU(2) &&
              battleDiceAm(6) &&
              (battleSlot(1) + battleSlot(2) + battleSlot(3) +
               battleSlot(4) + battleSlot(5) + battleSlot(6) == 21) &&
              battleWon()
)

achievement(
    title = "Dimension 20", points = 10, id = 639235,
    description = "Vanish at least 20 Ones at once in Endless or Time Limited Trial Mode.",
    trigger = gameStarted() && never(inMenu()) &&
              never(trialType(2)) &&
              inGameMode(0) &&
              dCollectPerFace(1) >= prev(dCollectPerFace(1))+20
)

achievement(
    title = "Loaded Dice", points = 10, id = 639236,
    description = "Get to level 6 in Endless Trial Mode by vanishing only a single die face.",
    trigger = gameStarted() && never(inMenu()) &&
              never(!trialType(0)) &&
              never(puzzleModeReset()) &&
              inGameMode(0) &&
              never(TrialEnd()) &&
              trigger_when(prev(TrialLevel(5)) && TrialLevel(6)) &&
              
              (vanishedAm() == dCollectPerFace(1) ||
              vanishedAm() == dCollectPerFace(2) ||
              vanishedAm() == dCollectPerFace(3) ||
              vanishedAm() == dCollectPerFace(4) ||
              vanishedAm() == dCollectPerFace(5) ||
              vanishedAm() == dCollectPerFace(6))
)

achievement(
    title = "Don't Push Your Luck", points = 10, id = 639237,
    description = "Achieve a 3 chain by only pushing dice in Endless or Time Limited Trial Mode.",
    trigger = gameStarted() && never(inMenu()) &&
              never(trialType(2)) &&
              inGameMode(0) &&
              never(!aquiFloor()) &&
              once(CurrentChainScore() == 0) &&
              prev(CurrentChainScore() == 2) &&
              CurrentChainScore() == 3
)

achievement(
    title = "Dice Collector", points = 10, id = 639238,
    description = "Vanish 12 of each die face in Time Limited Trial Mode.",
    trigger = gameStarted() && never(gameModeReset())&& never(inMenu()) &&
              never(!trialType(1)) &&
              inGameMode(0) &&
              trialType(1) &&
              measured(tally(6, prev(dCollectPerFace(1) < 12) && dCollectPerFace(1) >= 12,
                                prev(dCollectPerFace(2) < 12) && dCollectPerFace(2) >= 12,
                                prev(dCollectPerFace(3) < 12) && dCollectPerFace(3) >= 12,
                                prev(dCollectPerFace(4) < 12) && dCollectPerFace(4) >= 12,
                                prev(dCollectPerFace(5) < 12) && dCollectPerFace(5) >= 12,
                                prev(dCollectPerFace(6) < 12) && dCollectPerFace(6) >= 12))
)

achievement(
    title = "Dice with Death", points = 5, id = 639239,
    description = "Win a First to 3 Single Player Wars Mode game with Regular Dice.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(2) &&
              never(warsMultiplayer()) &&
              warsBestOf() >= 3 &&
              warsDiceType(5) &&
              once(warsWins() == warsBestOf()) &&
              starsOnScreen()
)

achievement(
    title = "Dice Dice Baby", points = 5, id = 6392,
    description = "Win a First to 3 Single Player Wars Mode game with Ice Dice.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(2) &&
              never(warsMultiplayer()) &&
              warsBestOf() >= 3 &&
              warsDiceType(7) &&
              once(warsWins() == warsBestOf()) &&
              starsOnScreen()
)

achievement(
    title = "Rock and/or Roll", points = 5,
    description = "Win a First to 3 Single Player Wars Mode game with Stone Dice.",
    trigger = gameStarted() && never(inMenu()) &&
              inGameMode(2) &&
              never(warsMultiplayer()) &&
              warsBestOf() >= 3 &&
              warsDiceType(8) &&
              once(warsWins() == warsBestOf()) &&
              starsOnScreen()
)



leaderboard(
    title = "Endless Trial - Level",
    description = "Reach the highest level you can in Endless Trial Mode.",
    start = gameStarted() && never(inMenu()) && never(!trialType(0)) &&
            inGameMode(0) && TrialResults(),
    submit = always_true(),
    cancel = always_false(),
    value = getLevel()
)

leaderboard(
    title = "Endless Trial - High Score",
    description = "Get the highest score you can in Endless Trial Mode.",
    start = gameStarted() && never(inMenu()) && never(!trialType(0)) &&
            inGameMode(0) && TrialResults(),
    submit = always_true(),
    cancel = always_false(),
    value = getScore(),
    format="SCORE"
)

leaderboard(
    title = "Endless Trial - Largest Chain Size",
    description = "Get the largest Chain Size you can in Endless Trial Mode.",
    start = gameStarted() && never(inMenu()) && never(!trialType(0)) &&
            inGameMode(0) && TrialResults(),
    submit = always_true(),
    cancel = always_false(),
    value = getChain()
)

leaderboard(
    title = "Endless Trial - Max Chain Score",
    description = "Get the largest Max Chain Score you can in Endless Trial Mode.",
    start = gameStarted() && never(inMenu()) && never(!trialType(0)) &&
            inGameMode(0) && TrialResults(),
    submit = always_true(),
    cancel = always_false(),
    value = getMCS()
)

leaderboard(
    title = "Time Limited Trial - High Score",
    description = "Get the highest score you can in Time Limited Trial Mode.",
    start = gameStarted() && never(inMenu()) && never(!trialType(1)) &&
            inGameMode(0) && TrialResults(),
    submit = always_true(),
    cancel = always_false(),
    value = getScore(),
    format="SCORE"
)

leaderboard(
    title = "Time Limited Trial - Largest Chain Size",
    description = "Get the largest Chain Size you can in Time Limited Trial Mode.",
    start = gameStarted() && never(inMenu()) && never(!trialType(1)) &&
            inGameMode(0) && TrialResults(),
    submit = always_true(),
    cancel = always_false(),
    value = getChain()
)

leaderboard(
    title = "Time Limited Trial - Max Chain Score",
    description = "Get the largest Max Chain Score you can in Time Limited Trial Mode.",
    start = gameStarted() && never(inMenu()) && never(!trialType(1)) &&
            inGameMode(0) && TrialResults(),
    submit = always_true(),
    cancel = always_false(),
    value = getMCS()
)

leaderboard(
    title = "Puzzle Mode - Total Number of Stars",
    description = "Get the most stars you can in Puzzle Mode, including Random Puzzles!",
    start = (gameStarted() && never(inMenu()) &&
             inGameMode(3) &&
             puzzleCurrent() < 256 &&
             movesAm() > 0 && puzzleCompletedDelay()) ||
             
             (gameStarted() && never(inMenu()) &&
             inGameMode(3) &&
             puzzleCurrent() > 256 &&
             dCollectPerFace(6) > 0 && puzzleCompletedDelay()),

    submit = always_true(),
    cancel = always_false(),
    value = getStarAm() + rPuzzleStars()
)
