local max, min = math.max, math.min
local floor = math.floor
local abs, rnd = math.abs, math.random
local roundUnit = MATH.roundUnit
local expApproach = MATH.expApproach
local lerp, cLerp, icLerp = MATH.lerp, MATH.cLerp, MATH.icLerp
local clamp = MATH.clamp
local lLerp = MATH.lLerp
local clampInterpolate = MATH.clampInterpolate

local ins, rem = table.insert, table.remove
local speedupSFX = { 0, 1, 1, 1, 2, 2, 2, 3, 3 }

---@class Question
---@field combo string[]
---@field name love.Text
---@field y number
---@field k number
---@field a number

---@class ReviveTask:Prompt
---@field progress number
---@field textObj love.Text
---@field shortObj love.Text
---@field progObj love.Text

---@class Game
local GAME = {
    --------------------------------------------------------------
    -- Global

    -- Progress
    cursorProg = 0,
    cursorHide = true,
    completion = { -- 0=not mastered, 1=mastered, 2=rev mastered
        EX = 0,
        NH = 0,
        MS = 0,
        GV = 0,
        VL = 0,
        DH = 0,
        IN = 0,
        AS = 0,
        DP = 0,
    },
    revUnlocked = false,
    CRprog = {
        f10 = 0,
        sr = 0,
        achvGet = 0,
        achvAll = 0,
    },
    overDevProgText = "Open ACHV page to refresh the over-dev progress.",

    -- Flags
    zenithTraveler = false,
    speedrunning = false,
    achvNotice = {},
    buttonHeld = {},

    -- Daily
    dailyHist = {},
    dailyHistDisp = {},
    dailyCombo = {},
    dailyActive = false,
    dailyPlayable = false,
    dailyReadySubmit = false,
    dailyCMD = nil,

    -- Festival
    fes_VALENTINE = false,
    fes_VALENTINE_TEXT = "FLOOD THE TOWER SIDE BY SIDE WITH WHAT COULD BE",
    fes_XMAS = false,
    fes_ZDAY = false,

    -- Palette
    clr_board = { 1, 1, 1 },
    clr_XMasText = { .4, .4, 1 },
    clr_XMasShade = { .2, .2, .42 },
    clr_ValentineText = { 1, .6, .8 },
    clr_ValentineShade = { .45, .3, .45 },
    clr_BaseText = { .7, .5, .3 },
    clr_BaseShade = { .3, .15, 0 },
    clr_text = { .7, .5, .3 },
    clr_shade = { .3, .15, 0 },
    clr_combo = {},

    -- BGM
    bgm_playing = false, ---@type ZC.bgmName | false
    bgm_playingName = false, ---@type ZC.bgmName | false Same as playing, but this distinguishes f0(r) and f1(r) for album page
    bgm_looping = false, ---@type boolean
    bgm_needSkip = false,
    bgm_needStop = false,
    bgm_beat = 0, ---@type number 0-1, envelope: /|/|/|

    -- Background
    bgX = 0,
    bgXdir = 0,
    bgH = 0,
    bgLastH = 0,
    bgK = 1,

    -- Giga anim
    giga_r = 0,
    giga_g = 0,
    giga_b = 0,
    giga_a = 0,
    giga_bgAlpha = 0,
    giga_textTimer = false,
    giga_isTera = false,

    -- UI Anim
    uiHide = 0,
    exTimer = 0,
    revTimer = 0,
    forfeitTimer = 0,
    f10Time = -2600,
    finishTime = -2600,
    deckPress = 0,
    impactGlow = {},
    throb = {
        card = 0,
        bg1 = 0,
        bg2 = 0,
        bg3 = 0,
        bg4 = 0,
    },

    -- Drawable
    avatar = nil, -- pfp
    cardHintText = {},
    windObj = {},
    windB = GC.newSpriteBatch(GC.load { w = 1, h = 1, { 'clear', 1, 1, 1, 1 } }, 260, 'static'),
    endFloorFstr = {},
    modIB = GC.newSpriteBatch(TEXTURE.modIcon),
    resIB = GC.newSpriteBatch(TEXTURE.modIcon),
    pieceFstr = {},
    pieceFstrObj = GC.newText(FONT.get(70, 'symbol')),

    -- Mod active state
    mod = { EX = 0, NH = 0, MS = 0, GV = 0, VL = 0, DH = 0, IN = 0, AS = 0, DP = 0 },
    comboMP = 0,
    comboZP = 1,
    hardMode = false,
    anyRev = false,
    revDeckSkin = false,

    -- Piece effects
    nightcore = false,
    slowmo = false,
    steadfast = false,
    closeCard = false,
    fastLeak = false,
    invisCard = false,
    invisUI = false,

    -- Board
    lifeShow = 0,
    lifeShow2 = 0,
    shakeTimer = 0,
    boardAnim = 0,
    boardDim = { 1, 1, 1 },
    boardColorPatch = {
        timer = 0,
        color = CLR.L,
    },

    --------------------------------------------------------------
    -- Game

    -- Basic states
    playing = false,
    isUltraRun = false,

    -- Statistics
    comboStr = "",
    prevPB = -2600,
    totalFlip = 0,
    totalQuest = 0,
    totalPerfect = 0,
    totalAttack = 0,
    totalSurge = 0,
    heightBonus = 0,
    peakRank = 0,
    rankTimer = {}, ---@type number[]
    inputStat = { 0, 0, 0 },     -- Mouse / Keyboard / Touch
    inputStatNorm = { 0, 0, 0 }, -- normalized inputStat

    -- Time
    time = 0,
    timerMul = 0,
    gigaTime = false, ---@type false | number
    questTime = 0,
    floorTime = 0,
    reviveTime = false, ---@type false | number
    secTime = {}, ---@type number[]

    -- Rank
    rank = 0,
    xp = 0,
    xpLockLevelMax = 0,
    xpLockLevel = 0,
    xpLockTimer = 0,
    rankupLast = false,
    leakSpeed = 0,

    -- Floor
    floor = 0,
    omega = false,
    negFloor = 0,
    negEvent = 0,
    height = 0,
    heightBuffer = 0,
    roundHeight = 0, -- for statistics and achievement
    fatigueSet = {}, ---@type {time:number, event:table, text:string, desc:string, color?:string, duration?:number, final?:true}[]
    fatigue = 0,
    animDuration = 0,

    -- Params
    attackMul = 0,
    maxQuestCount = 0,
    maxQuestSize = 0,
    extraQuestBase = 0,
    extraQuestVar = 0,
    questFavor = 0, -- Increase by floor. Higher questFavor will result in mods generated consecutively more often, in design
    dmgHeal = 0,
    dmgWrong = 0,
    dmgWrongExtra = 0,
    dmgTime = 0,
    dmgTimerMul = 1,
    dmgDelay = 0,
    dmgCycle = 0,
    lifeLeak = 0,
    dmgTimer = 0,

    -- Player
    fullHealth = 0,
    startingHealth = 20,
    life = 0,
    invincible = false,
    chain = 0,
    gigaspeed = false,
    gigaspeedEntered = 0, ---@type false | number time when enter
    gigaspeedFloor = {},
    teraspeedFloor = {},
    gigaCount = 0,
    teraCount = 0,
    teramusic = false,
    finishTera = false,
    atkBuffer = 0,
    atkBufferCap = 0,
    shuffleMessiness = 0, ---@type number | false
    lastCommit = {}, ---@type string[]

    -- Spike
    spikeTimer = 0,
    spikeCounter = 0,
    spikeCounterWeak = 0,
    maxSpike = 0,
    maxSpikeWeak = 0,

    -- KO
    koCount = 0,
    koCharge = 0,

    -- GV
    gravDelay = false, ---@type false | number
    gravTimer = false, ---@type false | number
    resetCount = 0,

    -- Ally (DP & rDP)
    onAlly = false,
    life2 = 0,
    rankLimit = 0,
    reviveCount = 0,
    reviveDifficulty = 0,
    koAlly = 0,
    currentTask = false, ---@type ReviveTask |false
    DPlock = false,
    lastFlip = 0, ---@type number | false
    switch_sickness = 0,
    hasseenDPnerf = false,

    -- Other singletons
    quests = {}, ---@type Question[]
    windupAnim = {}, ---@type Windup[]
    koBuffer = {}, ---@type {uid:string, timer:number, valid:boolean}[]
    koAnim = {}, ---@type {id1:love.Text, id2:love.Text, a:number, timer:number, pos:number, showP1:boolean, toOppo:boolean}[]
    reviveTasks = {}, ---@type ReviveTask[]
}

for i = 1, #ModData.deck do GAME.cardHintText[i] = GC.newText(FONT.get(50)) end
for i = 1, 62 do
    GAME.windObj[i] = { math.random(), math.random(), MATH.clampInterpolate(1, 0.5, 260, 2.6, i) }
    GAME.windB:add(0, 0)
end

local M = GAME.mod
local MD = ModData
local CD = Cards

function GAME.ultrafyComboName(n)
    return n:sub(1, 1) == '"' and '"ULTRA ' .. n:sub(n:sub(2, 4) == "THE" and 6 or 2) or "ULTRA " .. n
end

---Unsorted, like {'rEX','NH',...}
---@param real boolean current mod setting or literally selected cards
function GAME.getHand(real)
    local list = {}
    if real then
        -- FOR ULTIMATE SPEED
        if M.EX > 0 then ins(list, M.EX == 1 and 'EX' or 'rEX') end
        if M.NH > 0 then ins(list, M.NH == 1 and 'NH' or 'rNH') end
        if M.MS > 0 then ins(list, M.MS == 1 and 'MS' or 'rMS') end
        if M.GV > 0 then ins(list, M.GV == 1 and 'GV' or 'rGV') end
        if M.VL > 0 then ins(list, M.VL == 1 and 'VL' or 'rVL') end
        if M.DH > 0 then ins(list, M.DH == 1 and 'DH' or 'rDH') end
        if M.IN > 0 then ins(list, M.IN == 1 and 'IN' or 'rIN') end
        if M.AS > 0 then ins(list, M.AS == 1 and 'AS' or 'rAS') end
        if M.DP > 0 then ins(list, M.DP == 1 and 'DP' or 'rDP') end
        -- for i = 1, #MD.deck do
        --     local D = MD.deck[i]
        --     local level = M[D.id]
        --     if level == 1 then
        --         ins(list, D.id)
        --     elseif level == 2 then
        --         ins(list, 'r' .. D.id)
        --     end
        -- end
    else
        for i = 1, #CD do
            if CD[i].active then
                ins(list, CD[i].id)
            end
        end
    end
    return list
end

---@param list string[]
function GAME.getComboMP(list)
    return #table.concat(list) - #list
end

---@param list string[]
function GAME.getComboZP(list)
    local m = TABLE.getValueSet(list)
    local zp = 1
    if m.EX then zp = zp * 1.40 elseif m.rEX then zp = zp * 2.6 end
    if m.NH then zp = zp * 1.10 elseif m.rNH then zp = zp * (1.4 + .05 * (#list - 1)) end
    if m.MS then zp = zp * 1.20 elseif m.rMS then zp = zp * 1.7 end
    if m.GV then zp = zp * 1.10 elseif m.rGV then zp = zp * 1.2 end
    if m.VL then zp = zp * 1.10 elseif m.rVL then zp = zp * (1.2 + .02 * (#list - 1)) end
    if m.DH then zp = zp * 1.15 elseif m.rDH then zp = zp * 1.6 end
    if m.IN then zp = zp * 1.15 elseif m.rIN then zp = zp * 1.6 end
    if m.AS then zp = zp * 0.85 elseif m.rAS then zp = zp * 1.0 end
    if m.DP then zp = zp * 0.95 elseif m.rDP then zp = zp * 2.1 end
    if m.rMS and m.rGV then zp = zp * 1.1 end
    if m.rEX and m.rVL then zp = zp * 1.2 end
    if m.rDH and m.rIN then zp = zp * 1.4 end
    if m.rEX and m.rDP then zp = zp * 0.84 end

    local hardCnt = table.concat(list):count('r')
    if m.EX then hardCnt = hardCnt + 1 end
    if hardCnt >= 2 then zp = zp * 0.99 ^ (hardCnt - 1) end
    if zp > 99.98 then zp = 100 end -- Current Abyss: 99.99x

    return zp
end

local function modNameSorter(a, b) return MD.prio_name[a] < MD.prio_name[b] end
local function modCardSorter(a, b) return MD.prio_card[a] < MD.prio_card[b] end
local function trimR(s) return s:sub(2) end

---@param list string[] WILL BE SORTED!!!
---@param mode? 'ingame' | 'button' | 'rpc' | 'record'
function GAME.getComboName(list, mode)
    local len = #list
    if mode == 'ingame' then
        -- Empty
        if len == 0 then return {} end

        local fstr = {}

        -- Super set
        local comboText
        if not GAME.anyRev and not TABLE.find(list, 'DP') then
            comboText = len == 8 and [["SWAMP WATER"]] or len == 7 and [["SWAMP WATER LITE"]]
            if comboText then
                fstr = comboText:atomize()
                for i = #fstr, 1, -1 do
                    ins(fstr, i, i % #fstr <= 1 and CLR.dL or CLR.random(5))
                end
                return fstr
            end
        end

        -- Named combo
        local combo = (M.DH == 2 and ComboData.gameEX or ComboData.game)[table.concat(TABLE.sort(list), ' ')]
        if combo then
            fstr = combo.name:atomize()
            if URM and M.DH == 2 then
                -- Shuffle letters except first and last
                rem(fstr, #fstr)
                local e = rem(fstr)
                rem(fstr, 1)
                local s = rem(fstr, 1)
                TABLE.shuffle(fstr)
                ins(fstr, 1, s)
                ins(fstr, 1, "\"")
                ins(fstr, e)
                ins(fstr, "\"")
            end
            -- Random gray
            for i = #fstr, 1, -1 do
                ins(fstr, i, { MATH.rand(.872, 1), MATH.rand(.872, 1), MATH.rand(.872, 1) })
            end
            if M.IN == 0 then
                if #list == 1 then
                    -- Single color
                    local colors = { MD.color[list[1]] }
                    for i = 1, #fstr, 2 do
                        local org = fstr[i]
                        org[1] = expApproach(org[1], colors[1][1], .5)
                        org[2] = expApproach(org[2], colors[1][2], .5)
                        org[3] = expApproach(org[3], colors[1][3], .5)
                    end
                else
                    -- Multiple colors
                    local colors = TABLE.copy(list)
                    for _ = 1, 12 do
                        TABLE.shuffle(colors)
                        local confusingPair
                        for i = 1, #colors - 1 do
                            if abs(MD.colorEq[colors[i]] - MD.colorEq[colors[i + 1]]) <= 5 then
                                confusingPair = true
                            end
                        end
                        if not confusingPair then break end
                    end
                    for i = 1, #list do colors[i] = MD.color[colors[i]] end
                    colors = TABLE.transposeNew(colors)
                    local colorCnt = #colors[1]
                    local keep = clamp(#fstr / colorCnt * .05, .2, .6)
                    for i = 1, #fstr, 2 do
                        local org = fstr[i]
                        -- Attracted to closest color
                        local t = (i - 2) / (#fstr - 4) * (colorCnt - 1)
                        t = (t * keep + floor(t + .5) * (1 - keep)) / (colorCnt - 1)
                        org[1] = expApproach(org[1], lLerp(colors[1], t), .5)
                        org[2] = expApproach(org[2], lLerp(colors[2], t), .5)
                        org[3] = expApproach(org[3], lLerp(colors[3], t), .5)
                    end
                end
            end
            return fstr
        end

        -- Sort & Shuffle
        if M.DH == 2 then
            TABLE.shuffle(list)
        else
            table.sort(list, modNameSorter)
            if M.DH == 1 and MATH.roll((#list - 1) / 6.26) then
                local r1, r2 = rnd(#list), rnd(#list - 1)
                if r2 >= r1 then r2 = r2 + 1 end
                list[r1], list[r2] = list[r2], list[r1]
            end
        end

        -- General
        for i = 1, len - 1 do
            ins(fstr, MD.textColor[list[i]])
            ins(fstr, MD.adj[list[i]] .. " ")
        end
        ins(fstr, MD.textColor[list[len]])
        ins(fstr, MD.noun[list[len]])
        if M.IN > 0 then
            local r = rnd(0, 3)
            for i = 1, #fstr, 2 do
                r =
                    r == 0 and rnd(2, 3) or
                    r == 1 and 3 or
                    r == 2 and 0 or rnd(0, 1)
                fstr[i] = { 1, 1, 1, .6 + .13 * r }
            end
        elseif URM and M.NH == 2 then
            for i = 1, #fstr, 2 do
                fstr[i] = TABLE.copy(fstr[i])
                for j = 1, 3 do
                    fstr[i][j] = fstr[i][j] * .62 + .26
                end
            end
        end

        if URM and M.DH == 2 then
            for i = 1, #fstr do
                if type(fstr[i]) == 'string' then
                    fstr[i] = table.concat(TABLE.shuffle(fstr[i]:atomize()))
                end
            end
        end

        return fstr
    else
        -- Empty
        if len == 0 then return "" end

        -- Super Set
        if mode == 'button' and GAME.playing then
            local len_noDP = len - (TABLE.find(list, 'DP') and 1 or 0)
            if len_noDP >= 7 then
                return len_noDP == 7 and [["SWAMP WATER LITE"]] or [["SWAMP WATER"]]
            end
        else
            local cmbID = table.concat(list)
            if cmbID:count('r') >= 2 then
                local mp = GAME.getComboMP(list)
                if mp >= 8 then return RevSwampName[min(mp, #RevSwampName)] end
            else
                local len_noDP = len - (TABLE.find(list, 'DP') and 1 or 0)
                if len_noDP >= 7 then
                    return
                        cmbID:find('r') and (
                            len_noDP == 7 and [["AMBROSIA SODA"]] or
                            len_noDP == 8 and [["AMBROSIA WINE"]] or
                            [["AMBROSIA MOONSHINE"]]
                        ) or (
                            len_noDP == 7 and [["SWAMP WATER LITE"]] or
                            len_noDP == 8 and [["SWAMP WATER"]] or
                            [["SWAMP WATER PRO"]]
                        )
                end
            end
        end

        -- Named Combo
        local combo
        local cmbStr = table.concat(TABLE.sort(list), ' ')
        if mode == 'record' then
            combo =
                ComboData.menu[cmbStr] or
                M.DH == 2 and ComboData.gameEX[cmbStr]
            if combo then return combo.name end
            if M.DH == 2 and cmbStr:count('r') == #list then
                if #list == 1 then
                    combo = ComboData.gameEX[cmbStr]
                else
                    local cmbStrNoRev = table.concat(TABLE.sort(TABLE.applyeach(TABLE.copy(list), trimR)), ' ')
                    combo = ComboData.gameEX[cmbStrNoRev]
                end
            end
            if combo then return combo.name:sub(1, -2) .. "+" .. '"' end
        else
            combo = (
                (mode == 'rpc' or not GAME.playing) and ComboData.menu or
                M.DH == 2 and ComboData.gameEX or
                ComboData.game
            )[cmbStr]
            if combo then return combo.name end
        end

        -- General
        table.sort(list, modNameSorter)
        local str = ""
        for i = 1, len - 1 do str = str .. MD.adj[list[i]] .. " " end
        return str .. MD.noun[list[len]]
    end
end

function GAME.anim_setMenuHide(t)
    GAME.uiHide = t
    local w = SCN.scenes.tower.widgetList
    ---@cast w -nil
    w.stat.x = cLerp(60, -90, t * 1.5 - .5)
    w.stat:resetPos()
    w.chnl.x = cLerp(60, -90, t * 1.5)
    w.chnl:resetPos()
    w.conf.x = cLerp(-60, 90, t * 1.5 - .5)
    w.conf:resetPos()
    w.about.x = cLerp(-60, 90, t * 1.5)
    w.about:resetPos()
    MSG.setSafeY(75 * (1 - GAME.uiHide))
end

function GAME.anim_setMenuHide_finish()
    TEXTS.floorTime:set("")
end

function GAME.anim_setMenuHide_rev(t)
    GAME.anim_setMenuHide(1 - t)
end

function GAME.anim_setBoardAnim(t)
    GAME.boardAnim = t
end

function GAME.anim_setBoardAnim_rev(t)
    GAME.anim_setBoardAnim(1 - t)
end

function GAME.calculateFloor(h)
    for i = 1, #Floors - 1 do
        if h < Floors[i].top then return i end
    end
    return #Floors
end

function GAME.calculateNegFloor(h)
    for i = 1, #NegFloors - 1 do
        if h >= NegFloors[i].bottom then return i end
    end
    return #NegFloors
end

function GAME.calculateSurgeColor(c)
    local r, g, b, a
    if M.AS < 2 then
        r, g, b, a = CLR.HSL(
            26 / (c + 22) + 1.3, 1,
            icLerp(-260, 420, c),
            c < 8 and .26 or 1
        )
    else
        r, g, b, a = CLR.HSV(
            clampInterpolate(4, .76, 26, 0.926, c), 1, 1,
            .16
        )
    end

    if URM and M.NH == 2 then
        r, g, b = .626 + r * .26, .626 + g * .26, .626 + b * .26
    end
    return r, g, b, a
end

function GAME.task_gigaspeed()
    TWEEN.new(function(t) GAME.giga_textTimer = 1 - 2 * t end):setEase('Linear'):setDuration(2.6):run()
        :setOnFinish(function() GAME.giga_textTimer = false end)
end

function GAME.task_fatigueWarn()
    for _ = 1, 3 do
        for _ = 1, M.DP == 2 and 2 or 3 do SFX.play('warning', 1) end
        TASK.yieldT(1)
    end
end

function GAME.cancelBurn()
    for i = 1, #CD do CD[i].burn = false end
end

local function sortComp(a, b) return a.initOrder < b.initOrder end
function GAME.sortCards()
    table.sort(CD, sortComp)
    for _, C in ipairs(CD) do C.tempOrder = C.initOrder end
end

local function shuffleComp(a, b) return a.tempOrder < b.tempOrder end
function GAME.weakShuffleCards(phase)
    local sets = TABLE.copyAll(MessinessShuffleSets[phase] or MessinessShuffleSets[4])
    for _ = 1, sets.pop do
        TABLE.popRandom(sets)
    end

    for i = 1, #sets do
        local a, b = TABLE.popRandom(sets[i]), TABLE.popRandom(sets[i])
        CD[a].tempOrder, CD[b].tempOrder = CD[b].tempOrder, CD[a].tempOrder
    end
    table.sort(CD, shuffleComp)
    GAME.refreshLayout()
end

function GAME.shuffleCards(messiness)
    local order = {}
    for i = 1, #CD do order[i] = i end

    local attemptCnt = 0
    repeat
        -- Random swap x3
        for _ = 1, 3 do
            local p = rnd(#CD - 1)
            order[p], order[p + 1] = order[p + 1], order[p]
        end

        -- Calculate total distance
        local totalDist = 0
        for i = 1, #order do
            totalDist = totalDist + abs(order[i] - CD[i].initOrder) ^ 1.6
        end
        attemptCnt = attemptCnt + 1
    until totalDist >= messiness or attemptCnt >= 26

    -- Actual shuffling
    for i = 1, #order do CD[i].tempOrder = order[i] end
    table.sort(CD, shuffleComp)

    GAME.refreshLayout()
end

function GAME.genQuest()
    repeat
        local combo = {}
        local base = .72 + GAME.floor ^ .5 / 6 + GAME.extraQuestBase + icLerp(6200, 10000, GAME.height)
        local var = GAME.floor * .26 * GAME.extraQuestVar
        local r = MATH.clamp(base + var * abs(MATH.randNorm()), 1, GAME.maxQuestSize)

        GAME.atkBuffer = GAME.atkBuffer + r
        if GAME.atkBuffer > GAME.atkBufferCap then
            r = r - (GAME.atkBuffer - GAME.atkBufferCap)
            GAME.atkBuffer = GAME.atkBufferCap
        end
        GAME.atkBuffer = clamp(GAME.atkBuffer - (max(GAME.floor / 3, GAME.atkBufferCap / 4) + MATH.rand(-.62, .62)), 0, GAME.atkBufferCap)
        if M.DP > 0 then r = r * (GAME[GAME.getLifeKey(true)] == 0 and 1.26 or 1.1) end

        local pool = TABLE.copyAll(MD.weight)

        local lastQ = GAME.quests[#GAME.quests]
        if lastQ then
            -- Prevent 100% repeating
            pool[lastQ.combo[1]] = 0
            if M.NH == 2 then
                -- More probability to repeat last quest's mods on rNH
                for i = 2, #lastQ.combo do
                    pool[lastQ.combo[i]] = pool[lastQ.combo[i]] * 3.5
                end
            end
        end
        local questCount = MATH.clamp(MATH.roundRnd(r), 1, GAME.maxQuestSize)
        if questCount == 1 then
            -- Prevent 1-mod quest being DP
            pool.DP = 0
        elseif M.DH == 2 then
            -- Reduce DP on rDH
            pool.DP = pool.DP * .5
        end
        for _ = 1, questCount do
            local mod = MATH.randFreqAll(pool)
            pool[mod] = 0
            local p = TABLE.find(CD, CD[mod])
            if p then
                if p > 1 then
                    local left = CD[p - 1].id
                    pool[left] = max(pool[left] * (1 - GAME.questFavor * .01), 0)
                end
                if p < 9 then
                    local right = CD[p + 1].id
                    pool[right] = max(pool[right] * (1 - GAME.questFavor * .01), 0)
                end
            end

            ins(combo, mod)
        end

        if #combo >= 4 then
            local pwr = #combo * 2 - 7
            if TABLE.find(combo, 'DH') then pwr = pwr + 1 end
            local tone = GAME.nightcore and 12 or 0
            if GAME.slowmo then tone = tone - 12 end
            for i = 1, tone == 0 and 1 or 2 do
                SFX.play('garbagewindup_' .. MATH.clamp(pwr, 1, 5), 1 / i, 0, tone)
            end
            GAME.showWindup(pwr)
        end

        ins(GAME.quests, {
            combo = combo,
            name = GC.newText(FONT.get(70), GAME.getComboName(TABLE.copy(combo), 'ingame')),
            y = -260,
            k = .5,
            a = 0,
        })
    until #GAME.quests >= 3

    GAME.questTime = 0
    GAME.fault = false
    GAME.faultWrong = false
    GAME.dmgWrongExtra = 0
    GAME.gravTimer = false
    GAME.resetCount = 0
    for _, C in ipairs(CD) do C.touchCount, C.required, C.required2 = 0, false, false end
    for _, v in next, GAME.quests[1].combo do CD[v].required = true end
    if M.DP > 0 and GAME.quests[2] then for _, v in next, GAME.quests[2].combo do CD[v].required2 = true end end
end

function GAME.startRevive()
    TABLE.foreach(GAME.reviveTasks, function(t)
        t.textObj:release()
        t.shortObj:release()
        t.progObj:release()
    end)
    TABLE.clear(GAME.reviveTasks)
    if GAME.reviveDifficulty < 9999 then
        local power = min(GAME.floor + GAME.reviveDifficulty, 17)
        local maxOut = power == 17
        local powerList = TABLE.new(floor(power / 3), 3)
        if power % 3 == 1 then
            local r = rnd(3)
            powerList[r] = powerList[r] + 1
        elseif power % 3 == 2 then
            powerList[1] = powerList[1] + 1
            powerList[2] = powerList[2] + 1
            powerList[3] = powerList[3] + 1
            local r = power == maxOut and 2 or rnd(3)
            powerList[r] = powerList[r] - 1
        end
        TABLE.delete(powerList, 0)

        for _, pow in next, powerList do
            local options = {} ---@type Prompt[]
            for _, opt in next, RevivePrompts do
                if opt.rank[1] <= pow and pow <= opt.rank[2] and (not opt.cond or opt.cond()) then
                    local repeated
                    for _, t in next, GAME.reviveTasks do
                        if t._prompt == opt._prompt then
                            repeated = true
                            break
                        end
                    end
                    if not repeated then
                        ins(options, opt)
                    end
                end
            end
            if #options > 0 then
                local task = TABLE.copyAll(TABLE.getRandom(options))
                if task.init then task.init(task) end
                ---@cast task ReviveTask
                task.progress = 0
                task.textObj = GC.newText(FONT.get(30), task.text)
                task.shortObj = GC.newText(FONT.get(30), task.short)
                task.progObj = GC.newText(FONT.get(30), "0/" .. task.target)
                ins(GAME.reviveTasks, task)
            end
        end
        SFX.play('boardlock')
    else
        SFX.play('losestock')
    end
    GAME.currentTask = GAME.reviveTasks[1] or false
    GAME.DPlock = M.DP == 2
    GAME.reviveTime = 0
end

function GAME.incrementPrompt(prompt, value)
    if not GAME.playing then return end
    local t = GAME.currentTask
    if t and prompt == t.prompt then
        local oldProg = t.progress
        t.progress = min(t.progress + (value or 1), t.target)
        if floor(oldProg) ~= floor(t.progress) and not TASK.getLock('noIncrementSFX') then
            SFX.play('boardlock_clink')
            TASK.lock('noIncrementSFX', 0.026)
        end
        if t.progress >= t.target then
            GAME.currentTask = TABLE.next(GAME.reviveTasks, GAME.currentTask) or false
            if GAME.currentTask then
                SFX.play('boardlock_clear')
            else
                GAME.currentTask = false
                GAME.reviveCount = GAME.reviveCount + 1
                GAME.reviveDifficulty = GAME.reviveDifficulty + 1
                GAME[GAME.getLifeKey(true)] = GAME.fullHealth
                SFX.play('boardlock_revive')
                GAME.DPlock = false
                GAME.reviveTime = false
                GAME.switch_sickness = 0
                GAME.achv_maxReviveH = max(GAME.achv_maxReviveH or 0, GAME.roundHeight)
                if GAME.fatigueSet == Fatigue.rDP and GAME.fatigue >= 145 then IssueAchv('benevolent_ambition') end
            end
        end
        t.progObj:set(floor(t.progress) .. "/" .. t.target)
    end
end

function GAME.nixPrompt(prompt)
    if not GAME.playing then return end
    local t = GAME.currentTask
    if t and prompt == t.prompt then
        if t.progress >= 1 then
            SFX.play('boardlock_fail')
            TASK.lock('noIncrementSFX', 0.026)
        end
        t.progress = 0
        t.progObj:set(floor(t.progress) .. "/" .. t.target)
    end
end

function GAME.getLifeKey(another)
    if M.DP == 0 then return 'life' end
    return (GAME.onAlly ~= not another) and 'life' or 'life2'
end

function GAME.heal(hp)
    local k = GAME.getLifeKey()
    hp = MATH.clamp(hp, 0, GAME.fullHealth - GAME[k])
    GAME[k] = GAME[k] + hp
    GAME.incrementPrompt('heal', hp)

    GAME.refreshLifeState()
end

---@param dmg number
---@param reason 'wrong' | 'time'
---@param toAlly? boolean
function GAME.takeDamage(dmg, reason, toAlly)
    if GAME.currentTask then
        GAME.incrementPrompt('dmg_time')
        GAME.incrementPrompt('dmg_amount', dmg)
        if reason == 'time' then GAME.incrementPrompt('timedmg_time') end
    end

    local k = GAME.getLifeKey(toAlly)
    GAME[k] = max(GAME[k] - dmg, 0)
    SFX.play(
        toAlly and 'inject' or
        dmg <= 1.626 and 'damage_small' or
        dmg <= 4.2 and 'damage_medium' or
        dmg <= 2600 and 'damage_large' or
        'bombdetonate', .872
    )

    GAME.shakeTimer = min(dmg / 12, .62)

    GAME.achv_totalDmg = GAME.achv_totalDmg + dmg
    if not GAME.achv_perfectH then
        GAME.achv_perfectH = GAME.roundHeight
        if GAME.totalQuest >= 26 then SFX.play('btb_break') end
    end
    if not GAME.achv_noDamageH then
        GAME.achv_noDamageH = GAME.roundHeight
        if GAME.totalQuest >= 26 then SFX.play('btb_break') end
    end
    if not GAME.achv_protectH and GAME.comboStr == 'rDP' and min(GAME.life, GAME.life2) < 10 then
        GAME.achv_protectH = GAME.roundHeight
        if GAME.totalQuest >= 26 then SFX.play('btb_break') end
    end

    if GAME[k] <= .01 then -- Prevent float number precision error
        GAME[k] = 0
        GAME.achv_chain_noDeath = 0
        if GAME.invincible then
            GAME[k] = 0.26
        elseif GAME[GAME.getLifeKey(not toAlly)] > 0 then
            if toAlly then
                SFX.play('elim')
                GAME.koAlly = GAME.koAlly + 1
            else
                GAME.swapControl()
            end
            GAME.startRevive()
            GAME.dmgWrongExtra = 0 -- Being tolerant!
        else
            GAME.shakeTimer = .62
            GAME.finish(reason)
        end
    else
        GAME.refreshLifeState()
    end
end

function GAME.addHeight(h, realHeight, bypassDPlock)
    if GAME.DPlock and not bypassDPlock then return end
    h = h * (realHeight and 1 or GAME.rank / 4)
    GAME.heightBonus = GAME.heightBonus + h
    GAME.heightBuffer = GAME.heightBuffer + h
    if h >= 6 and TASK.lock('speed_tick_whirl', 2.6) then SFX.play('speed_tick_whirl') end
end

function GAME.setGigaspeedAnim(on)
    GAME.gigaspeed = on
    local s = GAME.giga_a
    if on then
        GAME.gigaspeedEntered = GAME.time
        GAME.gigaspeedFloor[GAME.floor] = true
        GAME.gigaCount = GAME.gigaCount + 1
        GAME.giga_isTera = false
        TWEEN.new(function(t) GAME.giga_a = lerp(s, 1, t) end):setUnique('giga'):run()
        TASK.removeTask_code(GAME.task_gigaspeed)
        TASK.new(GAME.task_gigaspeed)
        SFX.play('zenith_speedrun_start')

        if GAME.comboStr == "ASNHrVL" then SubmitAchv('zero_to_sixty', roundUnit(GAME.time, .01)) end
        if GAME.floor == 1 then IssueAchv('speedrun_speedrunning') end
        if GAME.comboMP >= 15 then IssueAchv('abyss_weaver') end
    else
        TWEEN.new(function(t) GAME.giga_a = lerp(s, 0, t) end):setDuration(GAME.floor == 10 and 6.26 or 3.55):setUnique('giga'):run()
    end
end

function GAME.startTeraAnim()
    GAME.teramusic = true
    GAME.teraspeedFloor[GAME.floor] = true
    GAME.teraCount = GAME.teraCount + 1
    GAME.giga_isTera = true
    TASK.removeTask_code(GAME.task_gigaspeed)
    TASK.new(GAME.task_gigaspeed)
    SFX.play('zenith_speedrun_start')
    PlayBGM('tera', true)
end

function GAME.stopTeraspeed(mode)
    GAME.teramusic = false
    if mode == 'drop' then
        PlayBGM('f' .. max(GAME.floor, GAME.negFloor), true)
    end
end

function GAME.readyShuffle(messiness, noSnd)
    if not messiness then return end
    GAME.shuffleMessiness = messiness
    if GAME.totalQuest > 0 then
        if not noSnd then SFX.play('rsg_go', 1, 0, Tone(2)) end
        for _, C in ipairs(CD) do C:shake() end
    end
end

function GAME.showFloorText(f, name, duration)
    if GAME.invisUI then return end
    TEXT:add {
        text = "Floor",
        x = 160, y = 305, k = 1, fontSize = 50,
        color = CLR.l7YS, duration = duration,
    }
    TEXT:add {
        text = tostring(f),
        x = 240, y = 295, k = 1.1, fontSize = 70,
        color = CLR.l7YS, duration = duration, align = 'left',
    }
    TEXT:add {
        text = name,
        x = 200, y = 360, k = 1, fontSize = 30,
        color = CLR.l7YS, duration = duration,
    }
end

function GAME.showWindup(lv)
    local attempt = 0
    local x, y
    while true do
        x, y = (62 + 26 * attempt) * MATH.rand(-1, 1), MATH.rand(-20, 20)
        for i = 1, #GAME.windupAnim do
            local w = GAME.windupAnim[i]
            if MATH.distance(x, y, w.x, w.y) < 62 then
                x = nil
                break
            end
        end
        if x then break end
        attempt = attempt + 1
    end
    ---@class Windup
    local w = {
        lv = 1,
        lvFin = lv,
        time = 0,
        bumpTime = .25,
        totalTime = 2 + .5 * (lv - 1),
        alpha = 1,
        x = x,
        y = y,
    }
    ins(GAME.windupAnim, w)
end

function GAME.getRandomUID()
    local lib = UsernameData[
    GAME.height < 0 and 1 or
    GAME.height < 1000 and 2 or
    GAME.height < 2600 and 3 or
    GAME.height < 6200 and 4 or
    5
    ]

    local uid
    local attempts = 0
    repeat
        uid = TABLE.getRandom(lib)
        attempts = attempts + 1
    until uid ~= STAT.uid and (TASK.lock('uid_used_' .. uid, 260) or attempts >= 26)

    if GAME.height < 0 then uid = uid:gsub("GUEST", "GHOST") end
    return uid
end

function GAME.awardKO(id1, id2, valid, toOppo)
    if valid then
        if GAME.playing then
            GAME.addHeight((M.EX == 2 and 8 or 15) * .26 * GAME.attackMul)
        end
        if toOppo and not id2:match("^GHOST%-") then GAME.koCount = GAME.koCount + 1 end
    end
    if toOppo then SFX.play('elim', .5) end
    ins(GAME.koAnim, 1, {
        id1 = GC.newText(FONT.get(30), id1),
        id2 = GC.newText(FONT.get(30), id2),
        a = 0,
        timer = 4.2,
        pos = 0,
        showP1 = id1 ~= id2,
        toOppo = toOppo,
    })
end

function GAME.upFloor()
    local roundFloorTime = roundUnit(GAME.floorTime, .001)
    local roundTime = roundUnit(GAME.time, .001)
    if GAME.floor == 1 then
        if GAME.comboStr == 'rEXrNHrVL' then SubmitAchv('hardcore_beginning', roundFloorTime) end
    elseif GAME.floor == 2 then
        if GAME.comboStr == 'EXVLrDPrIN' then SubmitAchv('love_hotel', roundFloorTime) end
    elseif GAME.floor == 3 then
        if GAME.comboStr == 'ASEXMS' then SubmitAchv('financially_responsible', roundFloorTime) end
    elseif GAME.floor == 4 then
        if GAME.comboStr == 'EXrDPrVL' then SubmitAchv('unfair_battle', roundFloorTime) end
    elseif GAME.floor == 5 then
        if GAME.comboStr == 'DHDP' then SubmitAchv('museum_heist', roundFloorTime) end
        if GAME.comboStr == 'ASINVL' and GAME.gigaCount == 0 then SubmitAchv('under_the_radar', roundTime) end
    elseif GAME.floor == 6 then
        if GAME.comboStr == 'EXVLrGV' then SubmitAchv('workaholic', roundFloorTime) end
    elseif GAME.floor == 7 then
        if GAME.comboStr == 'ASMSVL' then SubmitAchv('human_experiment', roundFloorTime) end
    elseif GAME.floor == 8 then
        if GAME.comboStr == 'DHEXGV' then SubmitAchv('thermal_anomaly', roundFloorTime) end
    elseif GAME.floor == 9 then
        SubmitAchv('ultra_dash', GAME.floorTime)
        if GAME.comboStr == 'ASGVMS' then SubmitAchv('dazed', GAME.rank) end
    end

    -- Update section time
    if GAME.floor > 0 then
        ins(GAME.secTime, GAME.floorTime)
        GAME.refreshSectionTime()
    end

    GAME.floor = GAME.floor + 1
    GAME.floorTime = 0
    if GAME.floor > 1 then
        if M.MS == 1 then
            GAME.readyShuffle(Floors[GAME.floor].MSshuffle)
        elseif M.MS == 2 and not URM then
            GAME.readyShuffle(GAME.floor * 2.6)
        end
    end

    GAME.questFavor =
        M.VL == 2 and 50 or (
            (M.EX > 0 and 0 or 33)
            - (M.MS > 0 and 25 or 0)
            - GAME.floor * 3
        )
    if M.GV > 0 then GAME.gravDelay = GravityTimer[M.GV][GAME.floor] end
    local F = Floors[GAME.floor]
    local e = F.event
    for i = 1, #e, 2 do
        if type(e[i + 1]) == 'number' then
            GAME[e[i]] = GAME[e[i]] + e[i + 1]
        else
            GAME[e[i]] = e[i + 1]
        end
    end
    if GAME.dmgTimer > GAME.dmgDelay then GAME.dmgTimer = GAME.dmgDelay end

    -- Text & SFX
    GAME.showFloorText(GAME.floor, Floors[GAME.floor].name, GAME.floor >= 10 and 8.72 or 4.2)
    if GAME.gigaspeed then
        SFX.play('zenith_split_cleared', 1, 0, Tone(-1))
    elseif GAME.floor > 1 then
        SFX.play('zenith_levelup_' .. ({ 'c', 'b', 'a', 'fsharp', 'e', GAME.anyRev and 'g' or 'a', 'ahalfsharp', 'e', 'e', 'a' })[GAME.floor])
    end

    -- End game
    if GAME.floor >= 10 then
        GAME.f10Time = love.timer.getTime()
        if GAME.gigaspeed then
            if GAME.dailyActive then
                if roundTime < STAT.dailyFast then
                    STAT.dailyFast = roundTime
                    STAT.dailyDate = os.date("%y.%m.%d %H:%M%p")
                    SaveStat()
                    GAME.dailyReadySubmit = true
                end
            end
            if roundTime < STAT.minTime then
                STAT.minTime = roundTime
                STAT.timeDate = os.date("%y.%m.%d %H:%M%p")
                SaveStat()
            end
            GAME.gigaTime = GAME.time
            GAME.setGigaspeedAnim(false)
            if GAME.teramusic then
                IssueAchv('blazing_speed')
                GAME.finishTera = true
            end
            GAME.stopTeraspeed('f10')

            local setStr = (GAME.anyUltra and 'u' or '') .. GAME.comboStr
            local t = BEST.speedrun[setStr]
            SFX.play('applause', GAME.time < t and t < 1e99 and 1 or .42)
            if GAME.time < t then
                BEST.speedrun[setStr] = roundTime
                SaveBest()
            end

            local _t
            if not STAT.badge.speedrun_1 then
                _t = 0
                for id in next, MD.name do if rawget(BEST.speedrun, id) then _t = _t + 1 end end
                if _t >= #MD.deck then IssueSecret('speedrun_1') end
            end
            if not STAT.badge.speedrun_2 then
                _t = 0
                for id in next, MD.name do if rawget(BEST.speedrun, 'r' .. id) then _t = _t + 1 end end
                if _t >= #MD.deck then IssueSecret('speedrun_2') end
            end
            if GAME.time <= 76.2 then IssueSecret('subluminal') end
            if GAME.time <= 42 then IssueSecret('superluminal') end
            if GAME.time - GAME.gigaspeedEntered >= 300 then IssueAchv('worn_out') end
            if GAME.steadfast and GAME.comboStr == 'rNH' then IssueSecret('true_ascetic') end
            if GAME.slowmo and GAME.comboStr == 'rMS' then IssueSecret('true_messy') end
            if GAME.nightcore and GAME.comboStr == 'rGV' then IssueSecret('true_master') end
            if GAME.fastLeak and GAME.comboStr == 'rVL' then IssueSecret('true_strength') end
            if GAME.closeCard and GAME.comboStr == 'rDH' then IssueSecret('true_devil') end
            if GAME.invisCard and GAME.comboStr == 'rIN' then IssueSecret('true_invis') end
            if GAME.invisUI and GAME.comboStr == 'rDP' then IssueSecret('true_couple') end
        end
        if (GAME.gigaspeed or GAME.inputStat[2] < 26) and URM and GAME.steadfast and GAME.slowmo and GAME.nightcore and GAME.fastLeak and GAME.closeCard and GAME.invisCard and GAME.invisUI and GAME.comboStr == 'rAS' then IssueSecret('true_magician') end

        if GAME.comboStr == '' then SubmitAchv('zenith_speedrun', roundTime) end
        SubmitAchv('zenith_speedrun_plus', roundTime)
        SubmitAchv('detail_oriented', GAME.totalFlip)
    end
    PlayBGM('f' .. GAME.floor)
    GAME.refreshRPC()
end

function GAME.setFatigueColor(mode)
    if mode == 'norm' then -- Normal
        GAME.boardColorPatch.color = { CLR.HEX "FF00C0" }
        GAME.boardColorPatch.timer = 5
    elseif mode == 'end' then -- Last original
        GAME.boardColorPatch.color = { CLR.HEX "FF0040" }
        GAME.boardColorPatch.timer = 15
    elseif mode == 'pos' then -- rDP Positive
        GAME.boardColorPatch.color = { CLR.HEX "FFB000" }
        GAME.boardColorPatch.timer = 5
    elseif mode == 'kill' then -- killscreen
        GAME.boardColorPatch.color = { CLR.HEX "B00000" }
        GAME.boardColorPatch.timer = 1e99
    end
end

function GAME.nextFatigue()
    local stage = GAME.fatigueSet[GAME.fatigue]
    local e = stage.event
    if type(e) == 'function' then
        e()
    else
        for i = 1, #e, 2 do
            GAME[e[i]] = GAME[e[i]] + e[i + 1]
        end
    end
    if stage.text then
        TEXT:add {
            text = stage.text,
            x = 800, y = 285, fontSize = 30, k = 1.5,
            style = 'score', duration = stage.duration or 5,
            inPoint = .1, outPoint = .26,
            color = stage.color or 'lM',
        }
        if stage.desc then
            TEXT:add {
                text = stage.desc,
                x = 800, y = 320, fontSize = 30,
                style = 'score', duration = stage.duration or 5,
                inPoint = .26, outPoint = .1,
                color = stage.color or 'lM',
            }
        end
        TASK.new(GAME.task_fatigueWarn)
        if not GAME.achv_level19capH then
            GAME.achv_level19capH = GAME.roundHeight
        end
    end
    if stage.final then
        if GAME.fatigueSet == Fatigue.normal then
            IssueAchv('final_defiance')
        elseif GAME.fatigueSet == Fatigue.rEX then
            IssueAchv('royal_resistance')
        elseif GAME.fatigueSet == Fatigue.rDP then
            IssueAchv('lovers_stand')
        end
    end

    GAME.fatigue = GAME.fatigue + 1
end

function GAME.downFloor()
    GAME.negFloor = GAME.negFloor + 1
    GAME.floorTime = 0
    if GAME.negFloor > 1 then
        if M.MS == 1 then
            GAME.readyShuffle(Floors[GAME.negFloor].MSshuffle)
        elseif M.MS == 2 and not URM then
            GAME.readyShuffle(GAME.negFloor * 2.6)
        end
    end

    GAME.questFavor =
        M.VL == 2 and 50 or (
            (M.EX > 0 and 0 or 33)
            - (M.MS > 0 and 25 or 0)
            - GAME.negFloor * 3
        )
    if M.GV > 0 then GAME.gravDelay = GravityTimer[M.GV][GAME.negFloor] end

    -- Text & SFX
    GAME.showFloorText(-GAME.negFloor, NegFloors[GAME.negFloor].name, 6.2)
    SFX.play('zenith_levelup_' .. ({ 'c', 'b', 'a', 'fsharp', 'e', GAME.anyRev and 'g' or 'a', 'ahalfsharp', 'e', 'e', 'a' })[GAME.floor])

    GAME.refreshRPC()
    if GAME.negFloor == 4 then
        PlayBGM('b6')
    elseif GAME.negFloor == 10 then
        PlayBGM('b10')
    elseif GAME.negFloor >= 7 then
        PlayBGM('f' .. GAME.negFloor)
    end
end

function GAME.nextNegEvent()
    local e = NegEvents[GAME.negEvent]
    if e.cond() then
        if type(e.event) == 'function' then
            e.event()
        elseif type(e.event) == 'table' then
            for i = 1, #e.event, 2 do
                if type(e.event[i + 1]) == 'number' then
                    GAME[e.event[i]] = GAME[e.event[i]] + e.event[i + 1]
                else
                    GAME[e.event[i]] = e.event[i + 1]
                end
            end
        end
        local sfx
        if e.text then
            TEXT:add {
                text = e.text,
                x = 800, y = 350, fontSize = 30, k = 1.5 * (e.size or 1),
                style = 'score', duration = e.duration or 5,
                inPoint = .1, outPoint = .26,
                color = e.color or 'lR',
            }
            sfx = 'counter'
        end
        SFX.play(e.sfx or sfx)
    end
    GAME.negEvent = GAME.negEvent + 1
end

local revLetter = setmetatable({
    P = "Ь", R = "ᖉ", T = "ꓕ", Q = "Ơ", U = "Ո", A = "Ɐ", L = "Γ", S = "Ƨ"
}, { __index = function(_, k) return k end })
function GAME.refreshRPC()
    local detailStr = "QUICK PICK"
    if M.EX > 0 then detailStr = "EXPERT " .. detailStr end
    if M.DP > 0 then detailStr = detailStr:gsub("QUICK", "DUAL") end
    if TestMode then detailStr = detailStr:gsub("PICK", "TEST") end
    if GAME.anyRev then detailStr = detailStr:gsub(".", revLetter) end

    local stateStr
    if GAME.playing then
        if GAME.dailyActive then
            stateStr = GAME.teramusic and "Daily SPEEDRUN: " or GAME.gigaspeed and "Daily speedrun: " or "Daily game: "
        else
            stateStr = GAME.teramusic and "SPEEDRUN: " or GAME.gigaspeed and "Speedrun: " or "In game: "
        end
        if GAME.negFloor > 1 then
            stateStr = stateStr .. "B" .. GAME.negFloor
        else
            stateStr = stateStr .. "F" .. (GAME.floor == 10 and GAME.omega and "Ω" or GAME.floor)
        end
        local hand = GAME.getHand(true)
        if #hand > 0 then
            local comboName = GAME.getComboName(hand, 'rpc')
            stateStr = stateStr .. " - "
            if GAME.anyUltra then
                comboName = GAME.ultrafyComboName(comboName)
            end
            stateStr = stateStr .. comboName
        end
    else
        stateStr = "Enjoying music"
        if GAME.bgm_playing and GAME.bgm_playing ~= 'f0' then
            stateStr = stateStr .. " (" .. GAME.bgm_playing:upper():gsub("R$", "-R") .. ")"
        end
        local pitch = URM and M.GV == 2 and 3 or M.GV
        if GAME.nightcore then pitch = pitch + 12 end
        if GAME.slowmo then pitch = pitch - 12 end
        if pitch ~= 0 then stateStr = stateStr .. (pitch > 0 and " (+" or " (") .. pitch .. ")" end
        if M.IN > 0 then stateStr = stateStr:gsub(".", { j = "r", s = "z", p = "b", c = "g", t = "d" }) end
    end

    DiscordState.needUpdate = true
    DiscordState.details = detailStr
    DiscordState.state = stateStr
    TASK.lock('RPC_update', 1.6)
end

local modIconPos = {
    { -2, -1.5 }, { -2, 0.5 }, { -1, -0.5 }, { -1, 1.5 },
    { 0,  -1.5 }, { 0, 0.5 }, { 1, -0.5 }, { 1, 1.5 },
    { 2, -1.5 }, { 2, 0.5 }, { 3, -0.5 }, { 3, 1.5 },
}
local function modIconSorter(a, b) return MD.prio_icon[a] < MD.prio_icon[b] end
function GAME.refreshModIcon()
    GAME.modIB:clear()
    local hand = GAME.getHand(true)
    table.sort(hand, modIconSorter)
    local quad, w, _
    if #hand == 1 then
        quad = URM and TEXTURE.modQuad_ultra[hand[1]] or TEXTURE.modQuad_ig[hand[1]]
        _, _, w = quad:getViewport()
        GAME.modIB:add(
            quad, 0, 0,
            0, .62, nil, w * .5, w * .5
        )
    elseif #hand == 2 then
        quad = URM and TEXTURE.modQuad_ultra[hand[2]] or TEXTURE.modQuad_ig[hand[2]]
        _, _, w = quad:getViewport()
        GAME.modIB:add(
            quad, 35, 0,
            0, .5, nil, w * .5, w * .5
        )
        quad = URM and TEXTURE.modQuad_ultra[hand[1]] or TEXTURE.modQuad_ig[hand[1]]
        _, _, w = quad:getViewport()
        GAME.modIB:add(
            quad, -35, 0,
            0, .5, nil, w * .5, w * .5
        )
    else
        local r = 35
        for x = 3, 2, -1 do
            for i = #hand, 1, -1 do
                if #hand[i] == x then
                    quad = x == 3 and URM and TEXTURE.modQuad_ultra[hand[i]] or TEXTURE.modQuad_ig[hand[i]]
                    _, _, w = quad:getViewport()
                    GAME.modIB:add(
                        quad,
                        modIconPos[i][1] * r, modIconPos[i][2] * r,
                        0, URM and x == 3 and .35 or .28, nil, w * .5, w * .5
                    )
                end
            end
        end
    end
end

function GAME.refreshResultModIcon()
    GAME.resIB:clear()
    local hand = GAME.getHand(true)
    table.sort(hand, modIconSorter)
    local quad, w, _
    if #hand == 1 then
        quad = URM and TEXTURE.modQuad_ultra_res[hand[1]] or TEXTURE.modQuad_res[hand[1]]
        _, _, w = quad:getViewport()
        GAME.resIB:add(
            quad, 0, 0,
            0, #hand[1] == 3 and .626 or .5, nil, w * .5, w * .5
        )
    elseif #hand == 2 then
        quad = URM and TEXTURE.modQuad_ultra_res[hand[2]] or TEXTURE.modQuad_res[hand[2]]
        _, _, w = quad:getViewport()
        GAME.resIB:add(
            quad, 35, 0,
            0, #hand[2] == 3 and .567 or .432, nil, w * .5, w * .5
        )
        quad = URM and TEXTURE.modQuad_ultra_res[hand[1]] or TEXTURE.modQuad_res[hand[1]]
        _, _, w = quad:getViewport()
        GAME.resIB:add(
            quad, -35, 0,
            0, #hand[1] == 3 and .567 or .432, nil, w * .5, w * .5
        )
    else
        local r = 35
        for x = 3, 2, -1 do
            for i = #hand, 1, -1 do
                if #hand[i] == x then
                    quad = URM and TEXTURE.modQuad_ultra_res[hand[i]] or TEXTURE.modQuad_res[hand[i]]
                    _, _, w = quad:getViewport()
                    GAME.resIB:add(
                        quad, modIconPos[i][1] * r, modIconPos[i][2] * r,
                        0, x == 3 and .36 or .3, nil, w * .5, w * .5
                    )
                end
            end
        end
    end
end

--------------------------------------------------------------

function GAME.refreshCurrentCombo()
    local hand = GAME.getHand(not GAME.playing)
    local comboName = GAME.getComboName(hand, 'button')
    if not GAME.playing and GAME.anyUltra and #hand > 0 then
        comboName = GAME.ultrafyComboName(comboName)
    end
    TEXTS.mod:set(comboName)
    if not GAME.playing then
        GAME.comboMP = GAME.getComboMP(hand)
        GAME.comboZP = GAME.getComboZP(hand)
        TEXTS.mpPreview:set(GAME.comboMP .. " MP")
        TEXTS.zpPreview:set(("%.2fx ZP"):format(GAME.comboZP))
        GAME.dailyActive =
            #GAME.getHand(true) == #GAME.dailyCombo and
            TABLE.equal(TABLE.sort(GAME.getHand(true)), TABLE.sort(TABLE.copy(GAME.dailyCombo)))

        RefreshHelpText()
    end
end

function GAME.refreshLayout()
    local baseDist = 110 + (M.EX > 0 and (URM and M.EX == 2 and -30 or -10) or 0) + M.VL * 20 + (GAME.closeCard and -30 or 0)
    local baseL, baseR = 800 - 4 * baseDist - 70, 800 + 4 * baseDist + 70
    local baseY = 726 + (URM and M.GV == 2 and 50 or 15 * M.GV)
    if FloatOnCard then
        local selX = 800 + (FloatOnCard - 5) * baseDist
        local dodge = M.VL == 0 and 250 or 230
        if URM and M.EX == 2 then dodge = dodge - 40 end
        for i = 1, #CD do
            local C = CD[i]
            if i < FloatOnCard then
                C.x = MATH.interpolate(1, baseL, FloatOnCard - 1, selX - dodge, i)
                if C.x ~= C.x then C.x = baseL end -- NaN check
            elseif i > FloatOnCard then
                C.x = MATH.interpolate(#CD, baseR, FloatOnCard + 1, selX + dodge, i)
                if C.x ~= C.x then C.x = baseR end -- NaN check
            else
                C.x = selX
            end
            C.y = GAME.steadfast and baseY or baseY - ((C.active and 45 or 0) + (i == FloatOnCard and 55 or 0))
        end
    else
        for i, C in ipairs(CD) do
            C.x = 800 + (i - 5) * baseDist
            C.y = GAME.steadfast and baseY or baseY - ((C.active and 45 or 0) + (i == FloatOnCard and 55 or 0))
        end
    end
end

function GAME.refreshCursor()
    local sum = 0
    for _, v in next, GAME.completion do
        sum = sum + v ^ 1.37851162325373
    end
    GAME.cursorProg = sum / 23.4
end

function GAME.refreshLockState()
    CD.EX.lock = STAT.maxFloor < 9
    CD.NH.lock = STAT.maxFloor < 2
    CD.MS.lock = STAT.maxFloor < 3
    CD.GV.lock = STAT.maxFloor < 4
    CD.VL.lock = STAT.maxFloor < 5
    CD.DH.lock = STAT.maxFloor < 6
    CD.IN.lock = STAT.maxFloor < 7
    CD.AS.lock = STAT.maxFloor < 8
    CD.DP.lock = not ACHV.intended_glitch
end

function GAME.refreshPBText()
    local setStr = (GAME.anyUltra and 'u' or '') .. table.concat(TABLE.sort(GAME.getHand(true)))
    local height = BEST.highScore[setStr]
    if height == 0 then
        TEXTS.pb:set("No score yet")
    else
        local time = BEST.speedrun[setStr]
        if time < 1e99 then
            TEXTS.pb:set(("BEST: %.1fm    GIGA: %.3f″"):format(height, time))
        else
            local f = 0
            for i = 1, #Floors do
                if height < Floors[i].top then
                    f = i
                    break
                end
            end
            TEXTS.pb:set(("BEST: %.1fm  <F%d>"):format(height, f))
        end
    end
end

function GAME.refreshSectionTime()
    local secTimeStr = ""
    for i = 1, #GAME.secTime do
        secTimeStr = secTimeStr .. ("%sF%s%s%s %s %.3f″"):format(
            (i > 1 and "\n" or ""),
            i == 11 and "Ω" or tostring(i),
            GAME.gigaspeedFloor[i] and "g" or "",
            GAME.teraspeedFloor[i] and "t" or "",
            not GAME.playing and i == #GAME.secTime and "x" or "-",
            GAME.secTime[i]
        )
    end
    TEXTS.floorTime:set(secTimeStr)
end

function GAME.refreshThemeColor()
    local r = GAME.anyRev and 1 or 0
    local toText = { lerp(GAME.clr_BaseText[1], .62, r), lerp(GAME.clr_BaseText[2], .1, r), lerp(GAME.clr_BaseText[3], .1, r) }
    local toShade = { lerp(GAME.clr_BaseShade[1], .1, r), lerp(GAME.clr_BaseShade[2], 0, r), lerp(GAME.clr_BaseShade[3], 0, r) }
    local fromText, fromShade = TABLE.copy(GAME.clr_text), TABLE.copy(GAME.clr_shade)
    TWEEN.new(function(p)
        for i = 1, 3 do
            GAME.clr_text[i] = lerp(fromText[i], toText[i], p)
            GAME.clr_shade[i] = lerp(fromShade[i], toShade[i], p)
        end
    end):setUnique('themeColor'):setDuration(.26):run()
end

function GAME.refreshRev()
    local hasRev = false
    for _, C in ipairs(CD) do
        if M[C.id] == 2 then
            hasRev = true
            break
        end
    end
    if hasRev ~= GAME.anyRev then
        GAME.anyRev = hasRev
        GAME.refreshUltra()

        local W
        W = SCN.scenes.tower.widgetList.stat
        W.fillColor[1], W.fillColor[2] = W.fillColor[2], W.fillColor[1]
        W.textColor[1], W.textColor[2] = W.textColor[2], W.textColor[1]
        W = SCN.scenes.tower.widgetList.chnl
        W.fillColor[1], W.fillColor[2] = W.fillColor[2], W.fillColor[1]
        W.textColor[1], W.textColor[2] = W.textColor[2], W.textColor[1]
        W = SCN.scenes.tower.widgetList.conf
        W.fillColor[1], W.fillColor[3] = W.fillColor[3], W.fillColor[1]
        W.textColor[1], W.textColor[3] = W.textColor[3], W.textColor[1]

        if not hasRev then GAME.revDeckSkin = false end

        local s, e = GAME.revTimer, hasRev and 1 or 0
        local x = (GAME.bgX + 1024) % 2048 - 1024
        TWEEN.new(function(t)
            GAME.bgX = lerp(x, 0, t)
            GAME.revTimer = lerp(s, e, t)
        end):setUnique('revSwitched'):setDuration(.26):run()

        GAME.refreshThemeColor()
    end
end

function GAME.refreshUltra()
    GAME.anyUltra = URM and GAME.anyRev
end

function GAME.refreshLifeState()
    local oldState = GAME.lifeState
    local hp = GAME[GAME.getLifeKey()]
    local newState
    if hp == GAME.fullHealth then
        newState = 'safe'
    else
        local dangerDmg = max(GAME.dmgWrong + GAME.dmgWrongExtra, GAME.dmgTime)
        newState = hp <= dangerDmg and 'danger' or 'safe'
    end
    if oldState ~= newState then
        GAME.lifeState = newState
        if newState == 'danger' then
            SFX.play('hyperalert')
        end
    end
end

function GAME.refreshDailyChallengeText()
    TEXTS.dcBest:set(
        STAT.dailyBest > 0 and
        ("%.0fm  %.0fZP"):format(STAT.dailyBest / GAME.getComboZP(GAME.dailyCombo), STAT.dailyBest)
        or ""
    )
    GAME.dailyPlayable = true
    for _, v in next, GAME.dailyCombo do
        if v:find('r') then
            if GAME.completion[v:sub(2)] == 0 then
                GAME.dailyPlayable = false
                break
            end
        else
            if CD[v].lock then
                GAME.dailyPlayable = false
                break
            end
        end
    end
    local str
    if GAME.dailyPlayable then
        local sortedDaily = TABLE.copy(GAME.dailyCombo)
        table.sort(sortedDaily, modCardSorter)
        str = "Today's Combo: " .. table.concat(sortedDaily, " ")
        local rev = str:match("r(%S+)")
        if not rev then
            local key = table.concat(TABLE.sort(sortedDaily), ' ')
            local combo = ComboData.menu[key] or ComboData.gameEX[key]
            if combo then
                str = str .. "   " .. combo.name
            end
        else
            str = str .. ("   (r$1 = reversed $1)"):repD(rev)
        end
        str = str .. "\nTry to get more ZP in one run using this mod combo.\n(Click: apply, Right-click: leaderboard)"
    else
        str = "Oops! Today's mod combo is not available for you...\nComplete more mods to unlock some content."
    end
    SCN.scenes.tower.widgetList.daily.floatText = str
    SCN.scenes.tower.widgetList.daily:reset()
end

function GAME.refreshPieceFstr()
    TABLE.clear(GAME.pieceFstr)
    for i = 1, #PieceData do
        if GAME[PieceData[i].id] then TABLE.append(GAME.pieceFstr, PieceData[i].piece) end
    end
    GAME.pieceFstrObj:set(GAME.pieceFstr)
end

function GAME.swapControl()
    if GAME[GAME.getLifeKey(true)] > 0 then
        GAME.onAlly = not GAME.onAlly
        GAME.refreshLifeState()
        return true
    end
end

function GAME.cancelAll(instant)
    if URM and M.VL == 2 and not UltraVlCheck('reset', instant) then return end

    TASK.removeTask_code(GAME.task_cancelAll)
    TASK.new(GAME.task_cancelAll, instant)
    if GAME.gravTimer and GAME.resetCount < 15 and not (URM and M.GV == 2) then GAME.gravTimer = GAME.gravDelay end
end

function GAME.task_cancelAll(instant)
    if GAME.playing and not instant then
        if GAME.resetCount == 0 then
            GAME.achv_noResetH = GAME.roundHeight
        end
        GAME.resetCount = GAME.resetCount + 1
        -- if GAME.achv_totalResetCount == 0 then
        --     if GAME.comboStr == 'ASDHNHVL' then
        --         SubmitAchv('minimalism', GAME.achv_maxChain)
        --         if GAME.totalQuest >= 26 then SFX.play('btb_break') end
        --     end
        -- end
        GAME.achv_totalResetCount = GAME.achv_totalResetCount + 1
    end
    local list = TABLE.copy(CD, 0)
    local needFlip = {}
    local spinMode = not instant and M.AS > 0
    for i = 1, #CD do
        needFlip[i] = spinMode or CD[i].active
    end
    local interval = not instant and .042 * (M.AS == 2 and .62 or 1) * (1 + 2 * M.NH) * (GAME.slowmo and 2.6 or 1) * (GAME.nightcore and 1 / 2.6 or 1)
    for i = 1, #list do
        if needFlip[i] then
            list[i]:setActive(true)
            if M.AS == 1 then
                list[i].burn = false
            end
            if interval then
                SFX.play('card_slide_' .. rnd(4), .62)
                TASK.yieldT(interval)
            end
        end
    end
end

local uMS_temp = {}
local uMS_CDsnapshot = {}
function GAME.commit(auto)
    if #GAME.quests == 0 then return end

    if URM and M.VL == 2 and not UltraVlCheck('start', auto) then return end

    if not auto and not GAME.achv_noManualCommitH then GAME.achv_noManualCommitH = GAME.roundHeight end

    local hand = TABLE.sort(GAME.getHand(false))
    local oldAllyHP = GAME[GAME.getLifeKey(true)]

    if #hand == 0 and GAME.questTime < .1 then return SFX.play('no') end

    if M.DP > 0 and not (GAME.achv_shareModH and GAME.achv_noShareModH) and GAME.totalQuest >= 1 then
        local noRep = #TABLE.subtract(TABLE.copy(hand), GAME.lastCommit) == #hand
        if noRep then
            if not GAME.achv_shareModH then
                GAME.achv_shareModH = GAME.roundHeight
                if GAME.totalQuest >= 10 then SFX.play('btb_break') end
            end
        else
            if not GAME.achv_noShareModH then
                GAME.achv_noShareModH = GAME.roundHeight
                if GAME.totalQuest >= 10 then SFX.play('btb_break') end
            end
        end
    end

    for _, id in next, GAME.lastCommit do CD[id].inLastCommit = false end
    GAME.lastCommit = TABLE.copy(hand)
    for _, id in next, GAME.lastCommit do CD[id].inLastCommit = true end

    local q1 = TABLE.sort(GAME.quests[1].combo)
    local q2 = M.DP > 0 and GAME.quests[2] and TABLE.sort(GAME.quests[2].combo)

    if GAME.currentTask then
        GAME.incrementPrompt('commit')
        GAME.nixPrompt('keep_no_commit')
        for i = 1, #MD.deck do
            local id = MD.deck[i].id
            if TABLE.find(hand, id) then
                GAME.incrementPrompt('commit_' .. id)
                GAME.incrementPrompt('commit_' .. id .. '_row')
                GAME.nixPrompt('commit_no_' .. id .. '_row')
            else
                GAME.incrementPrompt('commit_no_' .. id .. '_row')
                GAME.nixPrompt('commit_' .. id .. '_row')
            end
        end
        if #hand == 0 then
            GAME.incrementPrompt('commit_0')
            GAME.incrementPrompt('commit_0_row')
        else
            GAME.nixPrompt('commit_0_row')
            if not GAME.faultWrong then
                GAME.incrementPrompt('commit_' .. #hand .. 'card')
            end
        end
        local maxConn = 0
        local conn = 0
        for _, C in ipairs(CD) do
            if C.active then
                conn = conn + 1
                maxConn = max(maxConn, conn)
            else
                conn = 0
            end
        end
        if maxConn >= 2 then
            GAME.incrementPrompt('commit_conn_2')
            if maxConn >= 3 then
                GAME.incrementPrompt('commit_conn_3')
                if maxConn >= 4 then
                    GAME.incrementPrompt('commit_conn_4')
                end
            end
        else
            GAME.incrementPrompt('commit_no_conn')
        end
    end

    local correct, dblCorrect
    if TABLE.equal(hand, q1) then
        correct = 1
        dblCorrect = q2 and TABLE.equal(hand, q2)
    elseif q2 and TABLE.equal(hand, q2) then
        correct = 2
        GAME.incrementPrompt('pass_second')
    end

    if correct then
        if GAME.currentTask then
            GAME.incrementPrompt('pass')
            for i = 1, #hand do GAME.incrementPrompt('pass_' .. hand[i]) end

            if #hand >= 4 then
                GAME.incrementPrompt('pass_windup')
                if #hand >= 5 then
                    GAME.incrementPrompt('pass_windup3')
                end
            end
        end

        if GAME.lifeState == 'danger' then
            GAME.achv_clutchQuest = GAME.achv_clutchQuest + 1
            SFX.play('clutch')
        end

        GAME.heal((dblCorrect and 3 or 1) * GAME.dmgHeal)
        if MATH.between(Floors[GAME.floor].top - (GAME.height + GAME.heightBuffer), 0, 2) then GAME.addHeight(3, true) end

        local dp = TABLE.find(hand, 'DP')
        local attack = 3
        local surge = 0
        local xp = 0
        local check_achv_romantic_homicide
        if GAME.fault then
            -- Non-perfect
            if GAME.currentTask then
                GAME.incrementPrompt('pass_imperfect')
                GAME.incrementPrompt('pass_imperfect_row')
                GAME.nixPrompt('pass_perfect_row')
                GAME.nixPrompt('keep_no_imperfect')
                GAME.nixPrompt('pass_windup_inb2b')
            end
            if M.AS == 2 then attack = 0 end
            xp = xp + 2
            if GAME.chain < 4 then
                SFX.play('clearline', .62)
            else
                check_achv_romantic_homicide = M.DP == 2 and GAME.chain >= 62 and oldAllyHP == 0
                if GAME.currentTask then
                    if GAME.chain >= 4 and GAME.chain <= 10 and GAME.chain % 2 == 0 then
                        GAME.incrementPrompt('b2b_break_' .. GAME.chain)
                    end
                    if #hand >= 4 then
                        GAME.incrementPrompt('b2b_break_windup')
                        if #hand >= 5 then
                            GAME.incrementPrompt('b2b_break_windup3')
                        end
                    end
                end
                SFX.play('clearline')
                SFX.play(
                    GAME.chain < 7 and 'b2bcharge_blast_1' or
                    GAME.chain < 11 and 'b2bcharge_blast_2' or
                    GAME.chain < 23 and 'b2bcharge_blast_3' or
                    'b2bcharge_blast_4'
                )
                if GAME.chain >= 8 then SFX.play('thunder' .. rnd(6), clampInterpolate(8, .7, 16, 1, GAME.chain)) end
                local k = GAME.onAlly and 'life2' or 'life'
                local oldLife = GAME[k]
                while GAME.chain > 0 and GAME[k] < GAME.fullHealth do
                    GAME.chain = max(GAME.chain - 2, 0)
                    GAME[k] = min(GAME[k] + 1, GAME.fullHealth)
                end
                if GAME[k] > oldLife then GAME.incrementPrompt('heal', GAME[k] - oldLife) end
                if GAME.chain > 0 then surge = GAME.chain end
                local r, g, b = GAME.calculateSurgeColor(GAME.chain)
                table.insert(GAME.impactGlow, {
                    r = r,
                    g = g,
                    b = b,
                    x = 326,
                    y = 290,
                    t = clampInterpolate(4, .12, 26, .62, GAME.chain),
                    tk = GAME.slowmo and .06 or .26,
                })
            end
            GAME.chain = 0
            GAME.achv_chain_noDeath = 0

            if not GAME.achv_perfectH then
                GAME.achv_perfectH = GAME.roundHeight
                if GAME.totalQuest >= 26 then SFX.play('btb_break') end
            end
        else
            -- Perfect
            if GAME.currentTask then
                GAME.incrementPrompt('pass_perfect')
                GAME.incrementPrompt('pass_perfect_row')
                GAME.nixPrompt('pass_imperfect_row')
                GAME.nixPrompt('keep_no_perfect')
                if #hand >= 4 then
                    GAME.incrementPrompt('pass_windup_perfect')
                    if #hand >= 5 then
                        GAME.incrementPrompt('pass_windup3_perfect')
                    end
                    if GAME.chain >= 4 then
                        GAME.incrementPrompt('pass_windup_inb2b')
                    else
                        GAME.nixPrompt('pass_windup_inb2b')
                    end
                end
            end

            SFX.play(MATH.roll(.626) and 'clearspin' or 'clearquad', .5)
            if M.NH < 2 then attack = attack + 1 end
            if M.AS == 2 and GAME.chain >= 4 then attack = attack + 1 end
            xp = xp + 3

            if correct == 1 then
                GAME.chain = GAME.chain + 1
                if not GAME.DPlock then GAME.achv_chain_noDeath = GAME.achv_chain_noDeath + 1 end
                if GAME.chain < 4 then
                elseif GAME.chain < 8 then
                    if GAME.chain == 4 then SFX.play('b2bcharge_start', .8) end
                    SFX.play('b2bcharge_1', .8)
                elseif GAME.chain < 12 then
                    SFX.play('b2bcharge_2', .8)
                elseif GAME.chain < 24 then
                    SFX.play('b2bcharge_3', .7)
                else
                    SFX.play('b2bcharge_4', .626)
                end
            end

            GAME.totalPerfect = GAME.totalPerfect + (dblCorrect and 2 or 1)
            if not GAME.achv_noPerfectH then
                GAME.achv_noPerfectH = GAME.roundHeight
                if GAME.totalQuest >= 26 then SFX.play('btb_break') end
            end
            if not GAME.achv_noChargeH and GAME.chain >= 4 then
                GAME.achv_noChargeH = GAME.roundHeight
                if GAME.totalQuest >= 26 then SFX.play('btb_break') end
            end
        end
        if dblCorrect then
            attack = attack * 3
            xp = xp * 3
            GAME.chain = GAME.chain + 1
            GAME.achv_doublePass = GAME.achv_doublePass + 1
            if not GAME.DPlock then GAME.achv_chain_noDeath = GAME.achv_chain_noDeath + 1 end
            if not ACHV.lucky_coincidence then IssueAchv('lucky_coincidence') end
        end
        if GAME.switch_sickness >= 20 then
            if GAME.switch_sickness >= 20 then xp = xp * .5 end
            if GAME.switch_sickness >= 30 then attack = attack * .5 end
            if GAME.switch_sickness >= 40 then xp = xp * .4 end
            if GAME.switch_sickness >= 50 then attack = attack * .5 end
            if GAME.switch_sickness >= 60 then xp = xp * .3 end
            if not GAME.hasseenDPnerf and GAME.switch_sickness >= 40 then
                GAME.hasseenDPnerf = true
                GAME.extraQuestBase = GAME.extraQuestBase + .626
            end
        end
        if GAME.chain >= 4 then
            local chainCap = 6 * (max(GAME.floor, GAME.negFloor) + 2) ^ 2
            if GAME.chain > chainCap then
                GAME.chain = chainCap
                IssueSecret('sc_cap')
            end
            if GAME.chain == 4 then
                for i = 1, 3 do
                    SparkPS[i]:reset()
                    SparkPS[i]:setEmissionRate(0)
                end
            elseif GAME.chain % 8 == 0 then
                for i = 1, 3 do
                    SparkPS[i]:setEmissionRate(GAME.chain ^ .5 * .42 + rnd() * .5)
                end
            end
            if M.AS < 2 then
                TEXTS.chain:set(tostring(GAME.chain))
            else
                if GAME.chain <= 26 then
                    if GAME.chain == 4 then
                        WoundPS:reset()
                    end
                    local r = clampInterpolate(4, 26, 26, 62, GAME.chain)
                    WoundPS:setEmissionArea('uniform', r, r, 0, false)
                end
                if GAME.chain % 4 == 0 then
                    if GAME.chain <= 100 then
                        local s = 1 + GAME.chain / 200
                        ---@diagnostic disable-next-line
                        WoundPS:setSizes(0, 1 * s, .9 * s, .8 * s, .7 * s, .6 * s, .42 * s)
                    end
                end
                WoundPS:setEmissionRate(clampInterpolate(16, 1, 2600, 6.26, GAME.chain ^ 2))
                WoundPS:setLinearDamping(clampInterpolate(4, 1.2, 42, 0.626, GAME.chain))

                TEXTS.chain2:clear()
                local s = tostring(GAME.chain)
                local i = 0
                if s:sub(1, 1) == '1' then i = i - .35 end
                for c in string.gmatch(s, ".") do
                    i = i + 1
                    TEXTS.chain2:addf(
                        c, 260, 'center',
                        32 * (i - #s / 2 - .5), 0,
                        MATH.rand(-.12, .12), 1.26, 1.26, 129, 26
                    )
                end
            end

            GAME.achv_maxChain = max(GAME.achv_maxChain, GAME.chain)
            GAME.achv_maxChain_noDeath = max(GAME.achv_maxChain_noDeath, GAME.achv_chain_noDeath)
            if GAME.chain >= 75 and GAME.chain - (dblCorrect and 2 or 1) < 75 then
                SubmitAchv('perfect_speedrun', GAME.time)
            end
        end

        SFX.play(dp and 'zenith_start_duo' or 'zenith_start', .626, 0, Tone(12))

        if GAME.achv_escapeBurnt then
            GAME.achv_escapeBurnt = false
            GAME.achv_escapeQuest = GAME.achv_escapeQuest + 1
        else
            if GAME.comboStr == 'DHEXMSNHVLrAS' and not GAME.achv_artistTrinityH then
                GAME.achv_artistTrinityH = GAME.roundHeight
                if GAME.totalQuest >= 6 then SFX.play('btb_break') end
            end
        end
        if GAME.achv_felMagicBurnt then
            GAME.achv_felMagicBurnt = false
            GAME.achv_felMagicQuest = GAME.achv_felMagicQuest + 1
        end
        if GAME.resetCount % 2 == 1 then
            GAME.achv_obliviousQuest = GAME.achv_obliviousQuest + 1
        end

        -- Spike
        if GAME.spikeTimer <= 0 then
            GAME.spikeTimer = 0
            GAME.spikeCounter = 0
            GAME.spikeCounterWeak = 0
        end
        GAME.spikeTimer = MATH.clamp(
            GAME.spikeTimer + (attack + surge) / (12.6 + GAME.spikeCounter / 26),
            GAME.spikeCounter < 8 and 1.26 or .8,
            6.2
        )
        GAME.spikeCounter = GAME.spikeCounter + attack + surge
        GAME.maxSpike = max(GAME.maxSpike, GAME.spikeCounter)
        GAME.spikeCounterWeak = GAME.spikeCounterWeak + attack
        GAME.maxSpikeWeak = max(GAME.maxSpikeWeak, GAME.spikeCounterWeak)
        if GAME.spikeCounter >= 8 then TEXTS.spike:set(tostring(GAME.spikeCounter)) end

        if URM and M.NH == 2 then
            xp = xp + surge
            surge = 0
        end

        attack = attack + surge
        GAME.achv_altFromSurge = GAME.achv_altFromSurge + surge * GAME.rank / 4 * GAME.attackMul

        if M.DP > 0 then
            if oldAllyHP == 0 then
                xp = xp / 2
                attack = attack / 2
            elseif oldAllyHP > 0 and not GAME.achv_carriedH then
                GAME.achv_carriedH = GAME.roundHeight
                if GAME.totalQuest >= 26 then SFX.play('btb_break') end
            end
            if M.DP == 2 then
                GAME.takeDamage(URM and attack / 2.6 or attack / 4, 'wrong', oldAllyHP > 0)
                if not GAME.playing then return end
                if check_achv_romantic_homicide then IssueAchv('romantic_homicide') end
            end
        end

        attack = MATH.roundRnd(attack)

        if not GAME.DPlock then
            local kc = attack == 0 and 0 or dp and 6 or 1
            if dblCorrect then kc = kc * 2 end
            kc = kc + max(surge - 260 / surge, 0)
            if oldAllyHP == 0 then kc = kc / 2 end
            GAME.koCharge = GAME.koCharge + kc
        end

        GAME.incrementPrompt('send', attack)
        GAME.totalAttack = GAME.totalAttack + attack
        GAME.totalSurge = GAME.totalSurge + surge

        if attack > 0 then GAME.addHeight(attack * GAME.attackMul, false, oldAllyHP > 0) end
        GAME.xp = GAME.xp + attack + xp

        -- rMS shuffle
        if M.MS == 2 then
            local lastPos = GAME.lastFlip and TABLE.find(CD, CD[GAME.lastFlip]) or -26
            if URM then
                for i = 1, #CD do uMS_CDsnapshot[i] = CD[i] end
                local f = max(GAME.floor, GAME.negFloor)
                local messiness_expected = 3 + 2 * f
                local maxUnmoved = UltraMessinessMaxUnmoved[f]
                local cnt = 0
                repeat
                    if lastPos > 1 + 1 then
                        TABLE.clear(uMS_temp)
                        for i = 1, lastPos - 1 do uMS_temp[i] = CD[i] end
                        TABLE.shuffle(uMS_temp)
                        for i = 1, #uMS_temp do CD[i] = uMS_temp[i] end
                    end
                    if lastPos < #CD - 1 then
                        TABLE.clear(uMS_temp)
                        for i = lastPos + 1, #CD do uMS_temp[i - lastPos] = CD[i] end
                        TABLE.shuffle(uMS_temp)
                        for i = lastPos + 1, #CD do CD[i] = uMS_temp[i - lastPos] end
                    end

                    cnt = cnt + 1
                    local unmoveCnt = 0
                    for i = 1, #uMS_CDsnapshot do
                        if uMS_CDsnapshot[i] == CD[i] then
                            unmoveCnt = unmoveCnt + 1
                        end
                    end
                    if unmoveCnt <= maxUnmoved then
                        local totalDist = 0
                        for i = 1, #CD do
                            totalDist = totalDist + abs(i - TABLE.find(CD, uMS_CDsnapshot[i]))
                        end
                        if abs(totalDist - messiness_expected) <= 5 + cnt / 26 then break end
                    end
                until cnt >= 126
            else
                local w = max(GAME.floor, GAME.negFloor) <= 8 and 2 or 3
                local r
                repeat r = rnd(#CD - w + 1) until r > lastPos + 1 or r + w < lastPos
                if w == 2 then
                    CD[r], CD[r + 1] = CD[r + 1], CD[r]
                elseif w == 3 then
                    if MATH.roll() then
                        CD[r], CD[r + 1], CD[r + 2] = CD[r + 2], CD[r], CD[r + 1]
                    else
                        CD[r], CD[r + 1], CD[r + 2] = CD[r + 1], CD[r + 2], CD[r]
                    end
                end
            end
            GAME.refreshLayout()
        end

        if M.NH < 2 then GAME.cancelAll(true) end
        GAME.cancelBurn()
        GAME.dmgTimer = min(GAME.dmgTimer + max(2.6, GAME.dmgDelay / 2), GAME.dmgDelay)

        GAME.achv_artistTrinityBurnt = false
        for i = dblCorrect and 2 or 1, 1, -1 do
            local p = dblCorrect and i or correct
            rem(GAME.quests, p).name:release()
            GAME.totalQuest = GAME.totalQuest + 1
            if GAME.totalQuest == 40 then
                if GAME.comboStr == '' then SubmitAchv('clicker_speedrun', GAME.time) end
                if GAME.comboStr == 'ASrMS' then SubmitAchv('naga_eyes', GAME.time) end
                if GAME.comboStr == 'DPMSrNH' then SubmitAchv('scarcity_mindset', GAME.totalFlip) end
            elseif GAME.totalQuest == 41 then
                if GAME.comboStr == 'EXMS' then SubmitAchv('quest_rationing', GAME.roundHeight) end
            end
            if GAME.totalQuest > 7 and not GAME.achv_plonkH then
                GAME.achv_plonkH = GAME.roundHeight
            end
        end
        GAME.genQuest()

        if M.DP > 0 and (correct == 2 or dblCorrect) then
            if GAME.swapControl() then
                SFX.play('party_ready', MATH.clampInterpolate(15, 1, 40, .6, GAME.switch_sickness))
                GAME.switch_sickness = GAME.switch_sickness + 1
            end
        else
            GAME.switch_sickness = max(GAME.switch_sickness - .5, 0)
        end

        if GAME.shuffleMessiness then
            GAME.sortCards()
            if M.MS == 1 then
                GAME.weakShuffleCards(GAME.shuffleMessiness)
            elseif M.MS == 2 then
                GAME.shuffleCards(GAME.shuffleMessiness)
            end
            GAME.shuffleMessiness = false
        end

        if M.MS == 1 and GAME.floor >= 10 and GAME.totalQuest % 40 == 0 then GAME.readyShuffle(4) end
    else
        if GAME.currentTask then
            if #hand >= 7 and not TABLE.find(hand, 'DP') then
                GAME.incrementPrompt(#hand == 8 and 'commit_swamp' or 'commit_swamp_l')
            end
            if
                #hand + #q1 == 9 and
                #hand == #TABLE.subtract(TABLE.copy(hand), q1) or
                q2 and #hand + #q2 == 9 and
                #hand == #TABLE.subtract(TABLE.copy(hand), q2)
            then
                GAME.incrementPrompt('commit_reversed')
            end
        end

        GAME.fault = true
        GAME.faultWrong = true

        GAME.takeDamage(max(GAME.dmgWrong + GAME.dmgWrongExtra, 1), 'wrong')
        if not GAME.playing then return end
        GAME.dmgWrongExtra = GAME.dmgWrongExtra + .5

        if M.EX > 0 and M.NH < 2 then GAME.cancelAll(true) end
        if M.GV > 0 then GAME.gravTimer = GAME.gravDelay end
        if M.AS == 1 then GAME.cancelBurn() end
    end
end

-- The animation of all cards spinning & inactivating
local function task_startSpin()
    for _, C in ipairs(CD) do
        C.tempOrder = C.initOrder
        if C.active then C:setActive(true) end
    end
    for _, C in ipairs(CD) do
        C.lock = false
        if M.MS == 0 then
            if C.lock then
                C:flick()
            else
                C:spin()
            end
            TASK.yieldT(.01)
        end
    end
    if M.MS == 1 then
        GAME.weakShuffleCards(0)
    elseif URM and M.MS == 2 then
        TABLE.shuffle(CD)
        GAME.refreshLayout()
    elseif M.MS == 2 then
        GAME.shuffleCards(2.6)
    end
end
function GAME.start()
    -- Interrupt if game just finishes (non-forfeit)
    if TASK.getLock('cannotStart') then
        SFX.play('garbagerise')
        return
    end

    -- uVL interrupt
    if URM and M.VL == 2 and not UltraVlCheck('start') then return end

    -- UI things
    SCN.scenes.tower.widgetList.help:setVisible(false)
    SCN.scenes.tower.widgetList.help2:setVisible(false)
    SCN.scenes.tower.widgetList.daily:setVisible(false)
    TASK.unlock('sure_quit')
    TASK.unlock('sure_forfeit')
    MSG.clear()

    -- Stop BGM outro
    TASK.removeTask_code(Task_MusicEnd)

    -- Game start SFX
    SFX.play('menuconfirm', .8)
    SFX.play((M.DP > 0 or GAME.fes_VALENTINE and not GAME.anyRev) and 'zenith_start_duo' or 'zenith_start', 1, 0, Tone(0))

    if M.DP > 0 then IssueAchv('intended_glitch') end

    -- Basic states
    GAME.playing = true
    GAME.isUltraRun = GAME.anyUltra

    -- Statistics
    GAME.comboStr = table.concat(TABLE.sort(GAME.getHand(true)))
    GAME.prevPB = BEST.highScore[(GAME.isUltraRun and 'u' or '') .. GAME.comboStr]
    if GAME.prevPB == 0 then GAME.prevPB = -2600 end
    GAME.totalFlip = 0
    GAME.totalQuest = 0
    GAME.totalPerfect = 0
    GAME.totalAttack = 0
    GAME.totalSurge = 0
    GAME.heightBonus = 0
    GAME.peakRank = 1
    GAME.rankTimer = TABLE.new(0, 62)
    for k in next, GAME.inputStat do GAME.inputStat[k] = 0 end

    -- Time
    GAME.time = 0
    GAME.timerMul = 1
    GAME.gigaTime = false
    GAME.questTime = 0
    GAME.floorTime = 0
    GAME.reviveTime = false
    GAME.secTime = {}

    -- Rank
    GAME.rank = 1
    TEXTS.rank:set("R-1")
    GAME.xp = 0
    GAME.xpLockLevelMax = URM and M.NH == 2 and 1 or 5
    GAME.xpLockLevel = GAME.xpLockLevelMax
    GAME.xpLockTimer = 0
    GAME.rankupLast = false
    GAME.leakSpeed = ((M.EX > 0 or M.DP == 2) and 5 or 3) + (GAME.fastLeak and 8 or 0)

    -- Floor
    GAME.floor = 0
    GAME.omega = false
    GAME.negFloor = 1
    GAME.negEvent = 1
    GAME.height = 0
    GAME.heightBuffer = 0
    GAME.roundHeight = 0
    GAME.fatigueSet = Fatigue[M.EX == 2 and 'rEX' or M.DP == 2 and 'rDP' or 'normal']
    GAME.fatigue = 1
    GAME.animDuration = GAME.slowmo and 26 or 1

    -- Params
    GAME.attackMul = GAME.isUltraRun and .62 or 1
    GAME.maxQuestCount = M.NH == 2 and 2 or 3
    GAME.maxQuestSize = (M.NH < 2 and M.DH == 2) and 3 or 4
    GAME.extraQuestBase = M.NH == 2 and (M.DH > 0 and 2.42 - M.DH or 1.26) or M.DH == 1 and 0.26 or 0
    GAME.extraQuestVar = M.DH == 1 and .626 or 1
    GAME.questFavor = 0 -- Initialized in GAME.upFloor()
    GAME.dmgHeal = 2
    GAME.dmgWrong = 1
    GAME.dmgWrongExtra = 0
    GAME.dmgTime = 2
    GAME.dmgTimerMul = 1
    GAME.dmgDelay = 15
    GAME.dmgCycle = 5
    GAME.lifeLeak = 0
    GAME.dmgTimer = GAME.dmgDelay

    -- Player
    GAME.fullHealth = M.DP > 0 and 15 or 20
    GAME.startingHealth = GAME.fullHealth
    GAME.life = GAME.fullHealth
    GAME.invincible = false
    GAME.chain = 0
    GAME.gigaspeed = false
    GAME.gigaspeedEntered = false
    TABLE.clear(GAME.gigaspeedFloor)
    TABLE.clear(GAME.teraspeedFloor)
    GAME.gigaCount = 0
    GAME.teraCount = 0
    GAME.teramusic = false
    GAME.finishTera = false
    GAME.atkBuffer = 0
    GAME.atkBufferCap = 8 + (M.DH == 1 and M.NH < 2 and 2 or 0)
    GAME.shuffleMessiness = false
    GAME.lastCommit = {}

    -- Spike
    GAME.spikeTimer = 0
    GAME.spikeCounter = 0
    GAME.spikeCounterWeak = 0
    GAME.maxSpike = 0
    GAME.maxSpikeWeak = 0

    -- KO
    GAME.koCount = 0
    GAME.koCharge = 0

    -- Ally (DP & rDP)
    GAME.onAlly = false
    GAME.life2 = GAME.fullHealth
    GAME.rankLimit = 26000
    GAME.reviveCount = 0
    GAME.reviveDifficulty = 0
    GAME.koAlly = 0
    GAME.currentTask = false
    GAME.DPlock = false
    GAME.lastFlip = false
    GAME.switch_sickness = 0
    GAME.hasseenDPnerf = false
    if M.DP == 2 then
        GAME.rankLimit = 8 + 4 * M.EX
        GAME.dmgHeal = 3
    end
    GAME.refreshLifeState()

    -- Bump floor from 0 to 1 & initialize some variables related to floor
    GAME.upFloor()

    -- Generate quests
    TABLE.clear(GAME.quests)
    GAME.genQuest()

    -- Start a new starting animation
    TASK.removeTask_code(task_startSpin)
    TASK.new(task_startSpin)

    -- Start UI animation
    TWEEN.new(GAME.anim_setMenuHide):setOnFinish(GAME.anim_setMenuHide_finish):setDuration(GAME.slowmo and 2.6 or .26):setUnique('uiHide'):run()
    TWEEN.new(GAME.anim_setBoardAnim):setEase('OutQuad'):setDuration(GAME.slowmo and 4.2 or .42):setUnique('boardAnim'):run()

    -- Refresh UI things
    GAME.refreshModIcon()
    TABLE.clear(GAME.clr_combo)
    for k, v in next, M do
        if v > 0 then
            local c = TABLE.copy(MD.color[k])
            c[4] = nil
            ins(GAME.clr_combo, c)
        end
    end
    if #GAME.clr_combo > 0 then
        TABLE.shuffle(GAME.clr_combo)
        ins(GAME.clr_combo, TABLE.copy(GAME.clr_combo[1]))
        TABLE.transpose(GAME.clr_combo)
    end
    GAME.clr_board[1], GAME.clr_board[2], GAME.clr_board[3] = BoardColorData.r[1], BoardColorData.g[1], BoardColorData.b[1]
    GAME.boardColorPatch.timer = 0
    GAME.boardDim = { 1, 1, 1 }

    -- Reset achievement flags
    GAME.achv_plonkH = nil
    GAME.achv_perfectH = nil
    GAME.achv_demoteH = nil
    GAME.achv_carriedH = nil
    GAME.achv_noPerfectH = nil
    GAME.achv_noChargeH = nil
    GAME.achv_noManualCommitH = nil
    GAME.achv_noDamageH = nil
    GAME.achv_noKeyboardH = nil
    GAME.achv_shareModH = nil
    GAME.achv_noShareModH = nil
    GAME.achv_protectH = nil
    GAME.achv_noManualFlipH = nil
    GAME.achv_maxChain = 0
    GAME.achv_chain_noDeath = 0
    GAME.achv_maxChain_noDeath = 0
    GAME.achv_maxReviveH = nil
    GAME.achv_totalDmg = 0
    GAME.achv_clutchQuest = 0
    GAME.achv_escapeBurnt = false
    GAME.achv_escapeQuest = 0
    GAME.achv_felMagicBurnt = false
    GAME.achv_felMagicQuest = 0
    GAME.achv_artistTrinityH = nil
    GAME.achv_artistTrinityBurnt = false
    GAME.achv_obliviousQuest = 0
    GAME.achv_doublePass = 0
    GAME.achv_level19capH = nil
    GAME.achv_totalResetCount = 0
    GAME.achv_altFromSurge = 0
end

function GAME.clearResultStat()
    TEXTS.endHeight:set("")
    TEXTS.endFloor:set("")
    TEXTS.endResult:set("")
    TEXTS.zpChange:set("")
    TEXTS.floorTime:set("")
    TEXTS.rankTime:set("")
    GAME.resIB:clear()
end

---@param reason 'forfeit' | 'wrong' | 'time' | 'reset'
function GAME.finish(reason)
    -- UI things
    SCN.scenes.tower.widgetList.help:setVisible(not GAME.zenithTraveler)
    SCN.scenes.tower.widgetList.help2:setVisible(not GAME.zenithTraveler)
    SCN.scenes.tower.widgetList.daily:setVisible(not GAME.zenithTraveler)
    TABLE.clear(GAME.buttonHeld)
    MSG.clear()

    -- Reset tasks
    TASK.removeTask_code(GAME.task_cancelAll) -- Stop RESET/SPIN
    TASK.removeTask_code(task_startSpin)      -- Stop starting animation
    TASK.new(Task_MusicEnd)                   -- Start BGM outro

    -- Player being KO-ed & Invalidate buffered KOs
    GAME.awardKO(GAME.time > MATH.rand(6, 12) and GAME.getRandomUID() or STAT.uid, STAT.uid, false, false)
    for _, k in next, GAME.koBuffer do k.valid = false end

    -- Gameover SFX
    SFX.play(
        reason == 'forfeit' and 'detonated' or
        reason == 'wrong' and 'topout' or
        reason == 'time' and 'losestock' or
        'shatter', .8
    )

    -- Reset card states
    FloatOnCard = nil
    GAME.sortCards()
    for _, C in ipairs(CD) do
        if (M[C.id] > 0) ~= C.active then C:setActive(true) end
        if not C.active and not C.upright then C.upright = true end
        C.touchCount = 0
        -- C.required = false
        C.required2 = false
        C.inLastCommit = false
        C.burn = false
        C.charge = 0
    end
    GAME.refreshLayout()

    -- Shutdown game state
    GAME.playing = false
    if M.DH == 2 or URM and M.IN == 2 then GAME.finishTime = love.timer.getTime() end
    ins(GAME.secTime, GAME.floorTime)
    GAME.refreshSectionTime()
    GAME.life, GAME.life2 = 0, 0
    GAME.teramusic = false
    GAME.stopTeraspeed('fin')

    -- Update & Submit everything
    if GAME.totalQuest > 2.6 then
        LOG('info', ("[%s] (%s) F%d %.1fm in %.3fs"):format(reason, table.concat(GAME.getHand(true), ', '), GAME.floor, GAME.roundHeight, GAME.time))

        if GAME.floor >= 10 then
            local unlockRev = 0
            for k, v in next, M do
                if v > GAME.completion[k] then
                    if GAME.completion[k] == 0 then
                        unlockRev = unlockRev + 1
                        GAME.revUnlocked = true
                    end
                    GAME.completion[k] = v
                end
            end
            if (unlockRev > 0 or TABLE.countAll(GAME.completion, 1) > 0 and not GAME.anyRev and MATH.roll(.1)) and TABLE.countAll(GAME.completion, 2) == 0 then
                local hintText
                if unlockRev == 0 then
                    hintText = "You've already unlocked REVERSED MOD!\n"
                else
                    hintText = "You've already unlocked " .. (unlockRev == 1 and "a new REVERSED MOD!\n" or unlockRev .. " new REVERSED MODS!\n")
                end
                if MOBILE then
                    hintText = hintText .. [[
                        To activate it, press and hold the blue area at the left side,
                        then click on a card that has a star on it.
                    ]]
                else
                    hintText = hintText .. "\nActivate it by right-clicking on a card that has a star on it."
                end

                MSG('dark', STRING.trimIndent(hintText), 6.26)
                SFX.play('notify')
            end
            if GAME.height >= 12600 then
                IssueSecret('fepsilon')
            end
        end

        -- Statistics
        STAT.maxFloor = max(STAT.maxFloor, GAME.floor)
        if GAME.roundHeight > STAT.maxHeight then
            STAT.maxHeight = GAME.roundHeight
            STAT.heightDate = os.date("%y.%m.%d %H:%M%p")
        end
        STAT.totalGame = STAT.totalGame + 1
        STAT.totalTime = roundUnit(STAT.totalTime + GAME.time, .001)
        STAT.totalFlip = STAT.totalFlip + GAME.totalFlip
        STAT.totalQuest = STAT.totalQuest + GAME.totalQuest
        STAT.totalPerfect = STAT.totalPerfect + GAME.totalPerfect
        STAT.totalAttack = STAT.totalAttack + GAME.totalAttack
        STAT.totalHeight = roundUnit(STAT.totalHeight + abs(GAME.roundHeight), .1)
        STAT.totalBonus = roundUnit(STAT.totalBonus + abs(GAME.heightBonus), .1)
        STAT.totalFloor = STAT.totalFloor + (GAME.floor - 1) + (GAME.negFloor - 1)
        STAT.totalGiga = STAT.totalGiga + GAME.gigaCount + GAME.teraCount
        STAT.totalKO = STAT.totalKO + GAME.koCount
        STAT.totalRevive = STAT.totalRevive + GAME.reviveCount
        if GAME.floor >= 10 then
            STAT.totalF10 = STAT.totalF10 + 1
            if GAME.floorTime <= 6.26 then
                STAT.clockOutCount = STAT.clockOutCount + 1
                SubmitAchv('clock_out', STAT.clockOutCount, true)
            end
        end

        local sum = math.max(MATH.sum(GAME.inputStat), 1)
        for i = 1, 3 do GAME.inputStatNorm[i] = GAME.inputStat[i] / sum end

        -- ZP
        local zpGain = abs(GAME.roundHeight) * GAME.comboZP
        if GAME.roundHeight < 0 then zpGain = min(zpGain, 26000) end
        local newZP = STAT.zp +
            zpGain *                           -- base ZP gain
            icLerp(26, 16, STAT.zp / zpGain) * -- soft cap: slow down after 16x, stop at 26x
            (GAME.dailyActive and 2.6 or 1)    -- gain 2.6x on daily challenge

        -- ZP text animation
        TASK.new(function()
            local str = GAME.dailyActive and "%.0f ZP  (+%.0f, 260%%)" or "%.0f ZP  (+%.0f)"
            TEXTS.zpChange:set(str:format(zpGain, 0))

            local zpAdd = newZP - STAT.zp
            if zpAdd > 0 then
                STAT.zp = newZP
                STAT.peakZP = max(STAT.peakZP, STAT.zp)
                TASK.yieldT(0.626)
                TWEEN.new(function(t)
                    TEXTS.zpChange:set(str:format(zpGain, zpAdd * t))
                end):setTag('zpChange'):setEase('InOutCubic'):setDuration(2):run()
                SFX.play('ratingraise', zpAdd ^ .5 / 60)
            end
        end)

        -- Daily
        if GAME.dailyActive then
            STAT.dzp = max(STAT.dzp, zpGain)
            STAT.peakDZP = max(STAT.peakDZP, STAT.dzp)
            if zpGain > STAT.dailyBest then
                STAT.dailyBest = zpGain
                GAME.dailyReadySubmit = true
            end
            if GAME.floor >= 10 then
                if GAME.comboStr:find('r') then
                    if not STAT.dailyMastered then
                        STAT.dailyMastered = true
                        STAT.vipListCount = STAT.vipListCount + 1
                        SubmitAchv('vip_list', STAT.vipListCount)
                    end
                    if GAME.comboStr:count('r') >= 2 then
                        IssueAchv('its_kinda_rare')
                    end
                end
            end
        end
        if GAME.dailyReadySubmit then
            CurlRequest('submit')
            GAME.dailyReadySubmit = false
        end

        -- Best
        local hand = GAME.getHand(true)
        local setStr = (GAME.anyUltra and 'u' or '') .. GAME.comboStr
        local oldPB = BEST.highScore[setStr]
        if GAME.roundHeight > oldPB then
            BEST.highScore[setStr] = GAME.roundHeight
            if #hand > 0 and oldPB < Floors[9].top and GAME.floor >= 10 then
                local t
                local size, color, duration
                if GAME.comboMP >= 8 and GAME.comboStr:count('r') >= 2 then
                    if not YOU_LOST_THE_GAME then YOU_LOST_THE_GAME = love.data.decompress('string', 'deflate', love.data.decode('string', 'base64', "NY5bboMwEEW3MgvIJib2BE9lbOoHKv1DgRaUBCi0XX/HlfJ5jubeO+8w9ftwXYdxOEVYf8d96pfP+3gccJuvN7Ev8JiPYV+3TcAWmMb7cEpwbPOyiPPwvffL8bHuDyGGr5++tJ0tVyYBqBxInzRFbzGxdwCBlEWuxRpsvQIwaJNQg05T7R3nGuA1ky0n7C4UnAegt8SuyhxNOc2hwuRDB5ACuqhIoqIpaH6OaKJSoDChsl2UzphDy604dI4NP//BlkLZx1BjRVoXd/GBYkJriz93MUqa8J8ar9B2TSTgCI4kDMkQyAd/")):split(',') end
                    t = YOU_LOST_THE_GAME[GAME.comboMP]
                    local p = (GAME.comboMP - 8) / 10
                    color = { CLR.HSL(MATH.lerp(-.2, 0, p), 1, MATH.lerp(.626, .5, p)) }
                    size = GAME.comboMP == 18 and 2.6 or 1.626
                    duration = 12.6
                else
                    t = (GAME.anyUltra and "U-" or GAME.anyRev and "R-" or "") .. (#hand == 1 and "MOD" or "COMBO") .. " MASTERED"
                    size = 2.26
                    color = CLR.l6CbSS
                    duration = 6.2
                end
                TEXT:add {
                    text = t,
                    x = 800, y = 226, k = size, fontSize = 70,
                    style = 'beat', inPoint = .26, outPoint = .62,
                    color = color, duration = duration,
                }
                SFX.play('worldrecord', 1, 0, Tone(#hand == 1 and -1 or 0))
            elseif GAME.floor >= 2 then
                TEXT:add {
                    text = "PERSONAL BEST",
                    x = 800, y = 226, k = 2.6, fontSize = 70,
                    style = 'beat', inPoint = .26, outPoint = .62,
                    color = CLR.l6YSS, duration = 6.2,
                }
                SFX.play('personalbest', 1, 0, Tone(-.1))
            end
            SFX.play('applause', GAME.floor / 10)
            SaveBest()
        elseif GAME.roundHeight < BEST.lowScore[setStr] then
            BEST.lowScore[setStr] = GAME.roundHeight
            TEXT:add {
                text = "PERSONAL WORST",
                x = 800, y = 226, k = 2.6, fontSize = 70,
                style = 'beat', inPoint = .26, outPoint = .62,
                color = CLR.l3RSS, duration = 6.2,
            }
            SFX.play('ratinglower')
            SaveBest()
        end

        local resStr = {}
        for i = 1, #PieceData do
            if GAME[PieceData[i].id] then TABLE.append(resStr, PieceData[i].text) end
        end
        if #resStr > 0 then ins(resStr, " ") end
        TEXTS.endHeight:set(TABLE.append(resStr, { CLR.W, ("%.1fm"):format(GAME.roundHeight) }))
        local endFloorStr
        if GAME.roundHeight >= 0 then
            if GAME.floor >= 10 and GAME.omega then
                endFloorStr = "FΩ: " .. Floors[11].name
            else
                endFloorStr = ("F$1: $2"):repD(GAME.floor, Floors[GAME.floor].name)
            end
        else
            endFloorStr = ("B$1: $2"):repD((GAME.negFloor - 1) % 10 + 1, NegFloors[GAME.negFloor].name)
        end
        TABLE.clear(GAME.endFloorFstr)
        if GAME.gigaspeedEntered then
            if GAME.gigaTime then
                local t = GAME.gigaTime < 60 and roundUnit(GAME.gigaTime, .001) .. "s" or STRING.time_simp(GAME.gigaTime)
                if endFloorStr:find("F10") then
                    endFloorStr = endFloorStr .. "   in " .. t
                else
                    endFloorStr = endFloorStr .. "    F10 in " .. t
                end
                if GAME.finishTera then endFloorStr = endFloorStr .. "!!" end
            end
            for _, codepoint in STRING.u8codes(endFloorStr) do
                ins(GAME.endFloorFstr, STRING.u8char(codepoint))
            end
            local len = #GAME.endFloorFstr
            if GAME.finishTera then
                for i = len, 1, -1 do ins(GAME.endFloorFstr, i, { CLR.HSV(i / len, .42, 1) }) end
            else
                for i = len, 1, -1 do ins(GAME.endFloorFstr, i, { CLR.HSV(lerp(.026, .626, i / len), GAME.gigaTime and .6 or .2, 1) }) end
            end
            TEXTS.endFloor:set(GAME.endFloorFstr)
        else
            TEXTS.endFloor:set(endFloorStr)
        end

        local g = GAME
        TEXTS.endResult:set({
            CLR.L, ("Time  %s"):format(STRING.time_simp(g.time)),
            CLR.LD, g.gigaTime and ("  (F10 at %s)\n"):format(STRING.time_simp(g.gigaTime)) or "\n",
            CLR.L, ("Flip  %d"):format(g.totalFlip),
            CLR.LD, ("  (%.2f/s)\n"):format(g.totalFlip / g.time),
            CLR.L, ("Quest  %d"):format(g.totalQuest),
            CLR.LD, ("  (%.2f/s  %.1f%% Perf)\n"):format(g.totalQuest / g.time, g.totalPerfect / g.totalQuest * 100),
            CLR.L, ("Speed  %.1fm/s"):format(roundUnit(g.height / g.time, .1)),
            CLR.LD, ("  (max rank %d)\n"):format(g.peakRank),
            CLR.L, ("Attack  %d"):format(g.totalAttack),
            CLR.LD, ("  (%.1fapm %dsurge %dKOs)\n"):format(g.totalAttack / g.time * 60, g.totalSurge, g.koCount),
            CLR.L, ("Bonus  " .. (g.heightBonus >= 2600 and "%.0fm" or "%.1fm")):format(g.heightBonus),
            CLR.LD, abs(g.height) <= 2.6 and "" or ("  (%.1f%%  %.1fm/quest)"):format(g.heightBonus / g.height * 100, g.heightBonus / g.totalQuest),
        })

        local maxCSP = {}
        for i = 1, #GAME.rankTimer do ins(maxCSP, { i, GAME.rankTimer[i] }) end
        do
            local rankTimeCount = 11
            table.sort(maxCSP, function(a, b) return a[2] > b[2] end)
            local mainRank = maxCSP[1]

            table.sort(maxCSP, function(a, b) return a[1] < b[1] end)
            local bestPos, bestSum = 0, 0
            for i = min(mainRank[1], 62 - (rankTimeCount - 1)), max(mainRank[1] - (rankTimeCount - 1), 1), -1 do
                local sum = 0
                for j = i, i + (rankTimeCount - 1) do
                    sum = sum + maxCSP[j][2]
                end
                if sum > bestSum then
                    bestSum = sum
                    bestPos = i
                end
            end

            local rankTimeText = {}
            for i = bestPos + (rankTimeCount - 1), bestPos, -1 do
                ins(rankTimeText, { 1, 1, 1, max(maxCSP[i][2] / mainRank[2], .42) })
                ins(rankTimeText, ("Rank%d - %.1f″\n"):format(maxCSP[i][1], maxCSP[i][2]))
            end
            TEXTS.rankTime:set(rankTimeText)
        end

        GAME.refreshResultModIcon()

        -- Achievements
        local _t
        if not STAT.badge.mastery_1 then
            _t = 0
            for id in next, MD.name do if BEST.highScore[id] >= Floors[9].top then _t = _t + 1 end end
            if _t >= #MD.deck then IssueSecret('mastery_1') end
        end
        if not STAT.badge.mastery_2 then
            _t = 0
            for id in next, MD.name do if BEST.highScore['r' .. id] >= Floors[9].top then _t = _t + 1 end end
            if _t >= #MD.deck then IssueSecret('mastery_2') end
        end
        if TABLE.countAll(GAME.completion, 0) == 0 then
            IssueSpeedrunMilestone('star_9')
        end
        if TABLE.countAll(GAME.completion, 2) == #MD.deck then
            IssueAchv('false_god', STAT.badge.mastery_2)
            IssueSpeedrunMilestone('star_18')
        end
        if not STAT.srMilestone.mod_up and STAT.badge.speedrun_1 then IssueSpeedrunMilestone('mod_up') end
        if not STAT.srMilestone.mod_rev and STAT.badge.speedrun_2 then IssueSpeedrunMilestone('mod_rev') end
        if not STAT.srMilestone.rank_ss and CalculateCR() >= 19600 then IssueSpeedrunMilestone('rank_ss') end

        if not ACHV.the_harbinger then
            local allRevF5 = true
            for id in next, MD.name do
                if BEST.highScore['r' .. id] < Floors[4].top then
                    allRevF5 = false
                    break
                end
            end
            if allRevF5 then
                IssueAchv('the_harbinger')
            end
        end

        SubmitAchv('contender', STAT.totalGame, true, true)
        SubmitAchv('clicker', STAT.totalFlip, true, true)
        SubmitAchv('elegance', STAT.totalPerfect, true, true)
        SubmitAchv('garbage_offensive', STAT.totalAttack, true, true)
        SubmitAchv('tower_climber', STAT.totalHeight, true, true)
        SubmitAchv('what_ever_it_takes', STAT.totalKO, true, true)
        SubmitAchv('speed_player', STAT.totalGiga, true, true)
        _t = 0
        for id in next, MD.name do _t = _t + min(BEST.speedrun[id], 2600) end
        SubmitAchv('zenith_speedrunner', _t, true)
        _t = 0
        for id in next, MD.name do _t = _t + min(BEST.speedrun['r' .. id], 2600) end
        SubmitAchv('divine_speedrunner', _t, true)
        _t = 0
        for id in next, MD.name do _t = _t + BEST.highScore[id] end
        SubmitAchv('zenith_challenger', _t, true)
        _t = 0
        for id in next, MD.name do _t = _t + BEST.highScore['r' .. id] end
        SubmitAchv('divine_challenger', _t, true)

        SubmitAchv('multitasker', roundUnit(GAME.height * GAME.comboMP, .1))
        SubmitAchv('effective', zpGain)
        SubmitAchv('drag_racing', GAME.peakRank)
        SubmitAchv('space_race', GAME.peakRank * GAME.comboMP)
        table.sort(maxCSP, function(a, b) return a[1] > b[1] end)
        for i = 1, #maxCSP do
            if maxCSP[i][2] >= 60 then
                SubmitAchv('cruise_control', maxCSP[i][1])
                break
            end
        end
        SubmitAchv('empty_box', GAME.achv_noResetH or GAME.roundHeight)
        SubmitAchv('the_perfectionist', GAME.achv_perfectH or GAME.roundHeight)
        SubmitAchv('sunk_cost', GAME.achv_demoteH or GAME.roundHeight)
        SubmitAchv(GAME.comboStr, GAME.roundHeight)
        SubmitAchv('the_spike_of_all_time', GAME.maxSpikeWeak)
        SubmitAchv('the_spike_of_all_time_plus', GAME.maxSpike)
        SubmitAchv('slayer_of_the_tower', GAME.koCount)
        SubmitAchv('moon_struck', roundUnit(abs(GAME.roundHeight - 2202.8), .1))
        if GAME.roundHeight >= 6200 then IssueSecret('fomg') end
        SubmitAchv('plonk', GAME.achv_plonkH or GAME.roundHeight)
        SubmitAchv('psychokinesis', GAME.achv_noManualFlipH or GAME.roundHeight)
        if GAME.floor < 10 then SubmitAchv('divine_rejection', GAME.roundHeight) end
        if GAME.heightBonus / GAME.height * 100 >= 260 then IssueAchv('fruitless_effort') end
        if GAME.comboStr == 'DP' then
            if GAME.fes_VALENTINE then SubmitAchv('lovers_promise', GAME.roundHeight) end
        elseif GAME.comboStr == 'NH' then
            SubmitAchv('level_19_cap', GAME.achv_level19capH or GAME.roundHeight)
        elseif GAME.comboStr == 'AS' then
            SubmitAchv('talentless', GAME.achv_noKeyboardH or GAME.roundHeight)
        elseif GAME.comboStr == 'EXMS' then
            if GAME.totalQuest <= 40 then SubmitAchv('quest_rationing', GAME.roundHeight) end
        elseif GAME.comboStr == 'EXVL' then
            SubmitAchv('wax_wings', GAME.achv_demoteH or GAME.roundHeight)
        elseif GAME.comboStr == 'NHrGV' then
            SubmitAchv('clutch_main', GAME.achv_clutchQuest)
        elseif GAME.comboStr == 'ASDHMS' then
            SubmitAchv('the_escape_artist', GAME.achv_escapeQuest)
        elseif GAME.comboStr == 'DHEXMSNHVLrAS' then
            SubmitAchv('the_artist_trinity', GAME.achv_artistTrinityH or GAME.roundHeight)
        elseif GAME.comboStr == 'ASDHrIN' then
            SubmitAchv('the_oblivious_artist', GAME.achv_obliviousQuest)
        elseif GAME.comboStr == 'rGV' then
            SubmitAchv('spotless', GAME.achv_noDamageH or GAME.roundHeight)
        elseif GAME.comboStr == 'rAS' then
            SubmitAchv('arrogance', GAME.achv_noPerfectH or GAME.roundHeight)
        elseif GAME.comboStr == 'rDP' then
            SubmitAchv('overprotection', GAME.achv_protectH or GAME.roundHeight)
        elseif GAME.comboStr == 'DHVLrIN' then
            SubmitAchv('empurple', GAME.achv_noChargeH or GAME.roundHeight)
        elseif GAME.comboStr == 'rGVrINrMS' then
            SubmitAchv('the_masterful_juggler', GAME.achv_maxChain)
        elseif GAME.comboStr == 'VLrDPrNH' then
            SubmitAchv('toxic_codependence', GAME.achv_maxChain_noDeath)
        elseif GAME.comboStr == 'ASMSrGVrNH' then
            SubmitAchv('autoplay_is_awesome', GAME.achv_noManualCommitH or GAME.roundHeight)
        elseif GAME.comboStr == 'EXMSNHVLrAS' then
            SubmitAchv('faltered', GAME.achv_noChargeH or GAME.roundHeight)
        elseif GAME.comboStr == 'ASDHDP' then
            SubmitAchv('a_mutual_agreement', GAME.achv_shareModH or GAME.roundHeight)
        elseif GAME.comboStr == 'ASDPVL' then
            SubmitAchv('the_cheaters', GAME.achv_noShareModH or GAME.roundHeight)
        elseif GAME.comboStr == 'VLrGV' then
            SubmitAchv('fickle_fuel', roundUnit(GAME.achv_altFromSurge, .1))
        elseif GAME.comboStr == 'ASDHEXGVINMSNHVLrDP' then
            if GAME.floor >= 10 then IssueAchv('dusty_memories') end

            -- elseif GAME.comboStr == 'ASDHNHVL' then
            --     if GAME.achv_totalResetCount == 0 then
            --         SubmitAchv('minimalism', GAME.achv_maxChain)
            --     end
        end
        if M.EX < 2 and M.DP < 2 then
            SubmitAchv('speed_bonus', GAME.gigaCount + GAME.teraCount)
        end
        if M.DP > 0 then
            SubmitAchv('the_responsible_one', GAME.reviveCount)
            SubmitAchv('the_responsible_one_plus', GAME.reviveCount * GAME.comboMP)
            SubmitAchv('guardian_angel', GAME.achv_maxReviveH or 0)
            SubmitAchv('carried', GAME.achv_carriedH or GAME.roundHeight)
            if M.DP == 2 then
                SubmitAchv('the_unreliable_one', GAME.koAlly)
                if GAME.floor < 10 and GAME.time >= 600 and GAME.fatigueSet == Fatigue.rDP then
                    IssueSecret('rDP_meta')
                end
            end
        end
        if GAME.comboStr == '' then
            SubmitAchv('zenith_explorer', GAME.roundHeight)
            SubmitAchv('supercharged', GAME.achv_maxChain)
            SubmitAchv('the_spike_of_all_time_minus', GAME.maxSpikeWeak)
        else
            local revCount = GAME.comboStr:count('r')
            local len_noDP = #hand - (M.DP == 1 and 1 or 0)
            if len_noDP >= 7 then
                local sw = {
                    'swamp_water_lite',
                    'swamp_water',
                    'swamp_water_pro',
                }
                local swFin
                for i = len_noDP, 7, -1 do
                    if revCount > 0 then swFin = SubmitAchv(sw[i - 6] .. '_plus', GAME.roundHeight, swFin) or swFin end
                    swFin = SubmitAchv(sw[i - 6], GAME.roundHeight, swFin) or swFin
                end
            end
            if revCount >= 2 and GAME.comboMP >= 8 then
                for m = GAME.comboMP, 8, -1 do
                    SubmitAchv(RevSwampName[min(m, #RevSwampName)]:sub(2, -2):lower(), GAME.roundHeight, m < GAME.comboMP)
                end
            end
        end
        SubmitAchv('zenith_explorer_plus', GAME.roundHeight)
        SubmitAchv('supercharged_plus', GAME.achv_maxChain)
        if GAME.peakRank > GAME.rankLimit then
            IssueAchv('supraventricular_tachycardia')
            if TASK.lock('banAnim') then SCN.go('ban', 'none') end
        end
        if GAME.fullHealth <= 5 then IssueSecret('ultraheart') end
        if #GAME.secTime >= 10 and GAME.height < 0 then IssueSecret('universal_gravitation') end
        SaveStat()
        ReleaseAchvBuffer()
    else
        GAME.clearResultStat()
    end
    GAME.setGigaspeedAnim(false) -- This process resets some variables that are used in the previous process, so this has to be executed later

    -- B10 hints
    if URM and GAME.comboStr == 'rEX' then
        if (GAME.floor == 8 or GAME.floor == 9) and BEST.highScore.urEX < Floors[9].top then MSG('ultra', "You are going in the wrong direction.", 6.26) end
        if MATH.between(GAME.negFloor, 3, 4) then MSG('ultra', "You are not skilled enough.", 6.26) end
        if MATH.between(GAME.negFloor, 5, 6) then MSG('ultra', "You are doomed to fail here.", 6.26) end
        if MATH.between(GAME.negFloor, 7, 8) then MSG('ultra', "You are facing an insurmountable challenge.", 6.26) end
    end

    -- Refresh UI
    TWEEN.new(GAME.anim_setMenuHide_rev):setDuration(GAME.slowmo and 2.6 or .26):setUnique('uiHide'):run()
    TWEEN.new(GAME.anim_setBoardAnim_rev):setEase('InQuart'):setDuration(GAME.slowmo and 6.26 or 1.26):setUnique('boardAnim'):run()
    GAME.refreshLockState()
    GAME.refreshCurrentCombo()
    GAME.refreshPBText()
    TASK.unlock('dcTimer') -- Allow daily challenge refresh immediately
    GAME.refreshDailyChallengeText()
    GAME.prevPB = max(GAME.prevPB, GAME.height)
    GAME.refreshRPC()

    -- Lock some actions for a while
    if reason ~= 'forfeit' then
        TASK.lock('cannotStart', 1)
        TASK.lock('cannotFlip', .626)
    end

    collectgarbage()
end

local questStyle = {
    { k = 1.4, y = -48,  a = 1.0 },
    { k = 1.1, y = -128, a = 0.8 },
    { k = 0.9, y = -193, a = 0.5 },
}
local questStyleDP = {
    { k = 1.4, y = -45,  a = 1.0 },
    { k = 1.3, y = -128, a = 1.0 },
    { k = .85, y = -193, a = 0.7 },
}

local KBisDown = love.keyboard.isDown
function GAME.update(dt)
    GAME.spikeTimer = GAME.spikeTimer - dt
    GAME.shakeTimer = GAME.shakeTimer - dt
    for i = #GAME.windupAnim, 1, -1 do
        local w = GAME.windupAnim[i]
        w.bumpTime = w.bumpTime - (GAME.slowmo and dt / 2 or dt)
        if w.lv < w.lvFin then
            if w.bumpTime <= 0 then
                w.lv = w.lv + 1
                if w.lv <= w.lvFin then
                    w.bumpTime = .25
                end
            end
        end
        w.time = w.time + dt
        w.alpha = min((w.totalTime - w.time) * 5, 1)
        if w.time > w.totalTime then rem(GAME.windupAnim, i) end
    end

    for i = #GAME.koBuffer, 1, -1 do
        local k = GAME.koBuffer[i]
        k.timer = k.timer - dt
        if k.timer <= 0 then
            GAME.awardKO(STAT.uid, k.uid, k.valid, true)
            rem(GAME.koBuffer, i)
        end
    end
    for i = #GAME.koAnim, 1, -1 do
        local k = GAME.koAnim[i]
        k.pos = MATH.expApproach(k.pos, i, dt * 6.26)
        if k.a < 1 and k.timer > 0 then
            k.a = min(k.a + dt * 2.6, 1)
        elseif k.timer > 0 then
            k.timer = k.timer - dt
        elseif k.a > 0 then
            k.a = max(k.a - dt * 2.6, 0)
        else
            k.id1:release()
            k.id2:release()
            rem(GAME.koAnim, i)
        end
    end

    if not GAME.playing then return end

    if TestMode then
        if KBisDown(']') then
            GAME.xp = GAME.xp + dt * GAME.rank * 8
        elseif KBisDown('[') then
            GAME.xp = GAME.xp - dt * GAME.rank * 8
            if GAME.xp < 0 then GAME.xpLockTimer = 0 end
        end
        if KBisDown('=') then
            GAME.addHeight(dt * 260)
        elseif KBisDown('-') then
            GAME.addHeight(-dt * 260)
        end
        if KBisDown('backspace') and TASK.lock("test_freezeTimer", 1 / 26) then GAME.dmgTimer = GAME.dmgDelay end
        if KBisDown('rshift') and GAME.gravTimer then GAME.gravTimer = GAME.gravDelay end
        if KBisDown('\\') and TASK.lock("test_charge", 1 / 26) then
            GAME.chain = GAME.chain + 1
            if M.AS < 2 then
                TEXTS.chain:set(tostring(GAME.chain))
            else
                TEXTS.chain2:clear()
                TEXTS.chain2:addf(tostring(GAME.chain), 260, 'center', -130, -26)
            end
        end
        if KBisDown('return') and TASK.lock("test_eliminate", .26) then
            GAME.awardKO(STAT.uid, GAME.getRandomUID(), true, true)
        end
        if KBisDown('rshift') then
            GAME.time = GAME.time + dt * 62
        end
    end

    -- Update Rank & XP
    do
        local rank, xp = max(GAME.rank, 1), GAME.xp
        local oldRank = rank

        -- XP leak. rank_locked_until is represented by the countdown timer here.
        if GAME.xpLockTimer > 0 then
            GAME.xpLockTimer = max(GAME.xpLockTimer - dt, 0)
        else
            xp = xp - dt * GAME.leakSpeed * rank * (rank + 1) / 60
        end

        -- Rank limit
        if rank >= GAME.rankLimit then
            xp = min(xp, 4 * rank - .05)
            -- rank = GAME.rankLimit -- tetrio attempted to fix limit-breaking bug with this, not unapplied in ZC for gameplay design
        end

        local nextRankXP = 4 * rank
        local storedXP = 4 * (rank - 1)
        if xp < 0 then
            -- Demote, keeping the XP that belonged to the lower rank.
            if rank <= 1 then
                xp = 0
            else
                xp = xp + storedXP
                GAME.rankupLast = false
                rank = rank - 1
            end
        elseif xp >= nextRankXP then
            -- Promote. The lock starts before the fatigue level is decreased.
            xp = xp - nextRankXP
            rank = rank + 1

            GAME.rankupLast = true
            GAME.xpLockTimer = max(1, GAME.xpLockLevel)
            GAME.xpLockLevel = max(GAME.xpLockLevel - 1, 1)
        end

        -- A large XP gain after a promotion cancels the promotion fatigue.
        if GAME.rankupLast and xp >= 2 * (rank - 1) then
            GAME.xpLockLevel = GAME.xpLockLevelMax
        end

        -- Rank skipping?
        rank = floor(rank + xp / (4 * rank))

        if rank > oldRank then
            GAME.peakRank = max(GAME.peakRank, rank)
            TEXTS.rank:set("R-" .. rank)
            SFX.play('speed_up_' .. (speedupSFX[rank] or 4), .4 + .5 * GAME.xpLockLevel / (GAME.xpLockLevelMax + 1) * min(rank / 4, 1))
        elseif rank < oldRank then
            if GAME.gigaspeed then
                if rank < GigaSpeedReq[0] then
                    GAME.setGigaspeedAnim(false)
                    SFX.play('zenith_speedrun_end')
                    SFX.play('zenith_speedrun_end')
                    if MATH.between(GAME.height, Floors[9].top - 50, Floors[9].top) then IssueAchv('cut_off') end
                elseif GAME.teramusic and rank < TeraMusicReq[0] then
                    GAME.stopTeraspeed('drop')
                end
            end
            TEXTS.rank:set("R-" .. rank)
            SFX.play('speed_down', .4 + .5 * GAME.xpLockLevel / (GAME.xpLockLevelMax + 1))
            if not GAME.achv_demoteH then
                GAME.achv_demoteH = GAME.roundHeight
                if GAME.comboStr == 'EXVL' or GAME.floor >= 8 then SFX.play('btb_break') end
            end
        end

        if not GAME.gigaspeed and GAME.height > 0 and rank >= GigaSpeedReq[GAME.floor] then
            GAME.setGigaspeedAnim(true)
            GAME.refreshRPC()
        end
        if GAME.gigaspeed and not GAME.teramusic and rank >= TeraMusicReq[GAME.floor] then
            GAME.startTeraAnim()
            GAME.refreshRPC()
        end

        GAME.rank, GAME.xp = rank, xp
    end

    -- KO simulation
    GAME.koCharge = max(GAME.koCharge - dt * min(abs(GAME.height), 6200) / 2600, 0)
    while GAME.koCharge > 26 do
        GAME.koCharge = GAME.koCharge - 26
        local t = MATH.lerp(.62, 2.6, math.random() ^ 2)
        ins(GAME.koBuffer, {
            uid = GAME.getRandomUID(),
            timer = t + math.random() * .1,
            valid = true,
        })
    end

    -- Quest animattion
    local style = M.DP == 0 and questStyle or questStyleDP
    for i = 1, #GAME.quests do
        local Q = GAME.quests[i]
        local k = dt / GAME.animDuration
        Q.y = expApproach(Q.y, style[i].y, k * 35)
        Q.k = expApproach(Q.k, style[i].k, k * 26)
        Q.a = expApproach(Q.a, style[i].a, k * 26)
    end

    -- Timers
    STAT.srTimer_game = STAT.srTimer_game + dt
    GAME.time = GAME.time + dt * GAME.timerMul
    local r = min(GAME.rank, 62)
    GAME.rankTimer[r] = GAME.rankTimer[r] + dt
    GAME.questTime = GAME.questTime + dt
    GAME.floorTime = GAME.floorTime + dt
    if M.GV > 0 and not GAME.gravTimer and (URM and M.GV == 2 or GAME.questTime >= 2.6) and GAME.questTime - dt < 2.6 then
        GAME.gravTimer = GAME.gravDelay
    end
    if M.EX == 2 and GAME.floorTime > 30 then
        GAME.dmgWrong = GAME.dmgWrong + 0.05 * dt
    end
    if GAME.reviveTime then
        GAME.reviveTime = GAME.reviveTime + dt
        if M.DP == 2 and GAME.reviveTime > 60 then
            GAME.dmgHeal = GAME.dmgHeal - 0.05 * dt
        end
    end
    if GAME.time >= GAME.fatigueSet[GAME.fatigue].time then
        GAME.nextFatigue()
    end

    -- Gigaspeed timer text
    if GAME.gigaspeed then
        TEXTS.gigatime:set(("%02d:%06.3f"):format(floor(GAME.time / 60), GAME.time % 60))
    end

    -- Time-based revive prompt
    local t = GAME.currentTask
    if t and t.prompt:sub(1, 5) == 'keep_' then
        if t.prompt:sub(6, 12) == 'health_' then
            if t.prompt:sub(13) == GAME.lifeState then
                GAME.incrementPrompt(t.prompt, dt)
            else
                GAME.nixPrompt(t.prompt)
            end
        else
            GAME.incrementPrompt(t.prompt, dt)
        end
    end

    -- Height change
    local releaseHeight = GAME.heightBuffer
    GAME.heightBuffer = max(MATH.expApproach(GAME.heightBuffer, 0, dt * 6.3216), GAME.heightBuffer - 600 * dt)
    releaseHeight = releaseHeight - GAME.heightBuffer

    local oldHeight = GAME.height

    GAME.height = GAME.height + releaseHeight

    if not GAME.DPlock then
        if M.EX == 2 then
            if not URM then
                GAME.height = GAME.height - dt * (GAME.floor * (GAME.floor + 1) + 10) / 20
                GAME.height = max(GAME.height, Floors[GAME.floor - 1].top)
            else
                if GAME.negFloor > 0 then
                    if GAME.negFloor >= 2 then
                        GAME.height = min(GAME.height, NegFloors[GAME.negFloor - 1].bottom)
                    end
                    if GAME.negFloor < 10 then
                        local f = max(GAME.floor, GAME.negFloor)
                        local fallSpeed = (f * (f + 1) + 10) / 20
                        GAME.height = GAME.height - dt * fallSpeed
                    end
                end
                if GAME.height < NegFloors[GAME.negFloor].bottom then GAME.downFloor() end
                if GAME.height < NegEvents[GAME.negEvent].h then GAME.nextNegEvent() end
            end
        else
            GAME.height = GAME.height + GAME.rank / 4 * dt * icLerp(1, 6, Floors[GAME.floor].top - GAME.height)
        end
    end

    GAME.roundHeight = floor(GAME.height * 10) / 10

    if GAME.height >= Floors[GAME.floor].top then GAME.upFloor() end

    if floor(GAME.height * 2) > floor(oldHeight * 2) and TASK.lock('speed_tick', .026) then
        SFX.play('speed_tick_' .. rnd(4), clampInterpolate(4, 1, 12, .8, GAME.rank))
    end

    -- Gravity
    if M.GV > 0 and GAME.gravTimer then
        GAME.gravTimer = GAME.gravTimer - dt
        if GAME.gravTimer <= 0 then
            GAME.faultWrong = false
            GAME.commit(true)
        end
    end

    if GAME.floor >= 10 then
        -- Omega floor
        if not GAME.omega and GAME.height >= 6200 then
            GAME.omega = true
            GAME.showFloorText("Ω", Floors[11].name, 6.2)
            SFX.play('zenith_levelup_a', 1, 0, Tone(1))
            PlayBGM('fomg')
            ins(GAME.secTime, GAME.floorTime)
            GAME.refreshSectionTime()
            GAME.floorTime = 0
        end

        -- KM line text
        if TASK.lock('kmTimer', 1) then
            TEXTS.lineKM:set(tostring(roundUnit(GAME.bgH, 1000)))
        end
    end

    -- Life leak
    if GAME.lifeLeak > 0 then
        GAME.fullHealth = GAME.fullHealth - dt * GAME.timerMul * GAME.lifeLeak * (M.DP == 0 and 1 or .5)
        if GAME.fullHealth <= 0 then
            GAME.takeDamage(1e99, 'wrong')
        else
            GAME.life = min(GAME.life, GAME.fullHealth)
            GAME.life2 = min(GAME.life2, GAME.fullHealth)
        end
    end

    -- Damage
    GAME.dmgTimer = GAME.dmgTimer - dt / GAME.dmgTimerMul
    if GAME.dmgTimer <= 0 then
        GAME.dmgTimer = GAME.dmgCycle
        GAME.takeDamage(GAME.dmgTime, 'time')
    end
end

return GAME
