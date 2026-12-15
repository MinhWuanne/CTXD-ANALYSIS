local UltSkillUI = class("UltSkillUI")

UltSkillUI.LOCS = {}
for _, side in pairs({BattleConstants.Side.ATT, BattleConstants.Side.DEF}) do
    UltSkillUI.LOCS[side] = {}
    for _, loc in pairs(BattleConfig.GetLocsOfSide(side)) do
        table.insert(UltSkillUI.LOCS[side], loc)
    end
end

function UltSkillUI:ctor(ui)
    self.ui = ui
    self.ui:Hide()

    self.boxTroops = wolf.UnitUIMgr:GetUINode(self.ui, "Box_troops")

    self.boxTroops:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event)
        local idx = event:GetData_object():GetIndex() + 1
        local ui = self.boxTroops:GetItemControl(idx - 1)
        local imgCastEnable = wolf.UnitUIMgr:GetUINode(ui, "cast_enable")
        imgCastEnable:SetLocalAlpha(0)

        self:RefreshTroop_(self.troops[idx], true)
    end)

    self.refreshTroopFunc = function(troopEntity)
        self:RefreshTroop_(troopEntity, false)
    end
    self.modifyTroopHPMaxFunc = function(troopEntity)
        self:ModifyTroopHPMax_(troopEntity)
    end
    self.clearTargetWhenOverFunc = function(troopEntity)
        self.targetWhenOver:RemoveEventListener(BattleConstants.EventType.TROOP_DIE, self.clearTargetWhenOverFunc)
        self.targetWhenOver = nil
    end
    self.targetDieFunc = function(troopEntity)
        self:SelectTarget(self:CalcDefaultTarget_())
        if nil ~= self.targetCur then
            MessageInfo.ShowMsgError("battle_ultimate_skill_target_changed")
        end
    end

    self.controllerSide = BattleConstants.TROOP_LOC_NONE

    self.targetCur = nil
    self.targetWhenOver = nil

    self.isStarted = false
end

function UltSkillUI:Dispose()
    self:Over()

    self.refreshTroopFunc = nil
    self.refreshTroopAllFunc = nil
    self.modifyTroopHPMaxFunc = nil
    self.targetDieFunc = nil

    self.ui = nil
end

function UltSkillUI:Start(controllerSide)
    if true == self.isStarted then return end

    self.controllerSide = controllerSide
    self.troops = {}

    local troopEntity
    for idx, loc in pairs(UltSkillUI.LOCS[self.controllerSide]) do
        troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(loc)
        if nil ~= troopEntity and not troopEntity:GetData().isSoldierTroop and not troopEntity:GetData().isChariot then
            table.insert(self.troops, troopEntity)
            troopEntity:AddEventListener(BattleConstants.EventType.TROOP_SP_CHANGED, self.refreshTroopFunc)
            troopEntity:AddEventListener(BattleConstants.EventType.TROOP_HP_CHANGED, self.refreshTroopFunc)
            troopEntity:AddEventListener(BattleConstants.EventType.TROOP_HP_MAX_CHANGED, self.modifyTroopHPMaxFunc)
            troopEntity:AddEventListener(BattleConstants.EventType.TROOP_BUFF_ADDED, self.refreshTroopFunc)
            troopEntity:AddEventListener(BattleConstants.EventType.TROOP_BUFF_REMOVED, self.refreshTroopFunc)
            troopEntity:AddEventListener(BattleConstants.EventType.TROOP_ENTER_ULTIMATE_SKILL_CASTING, self.refreshTroopFunc)
            troopEntity:AddEventListener(BattleConstants.EventType.TROOP_QUIT_ULTIMATE_SKILL_CASTING, self.refreshTroopFunc)
            troopEntity:AddEventListener(BattleConstants.EventType.TROOP_DIE, self.refreshTroopFunc)
        end
    end

    self.boxTroops:SetItemNum(#self.troops)
    if nil == next(self.troops) then
        self.ui:Hide()
    else
        self.ui:Show()
        self.ui:SetLocalPos(cc.p(470 - (140 * (#self.troops - 1))  - self.ui:GetSize().x, self.ui:GetLocalPos().y))
    end

    if BattleConfig.ULTIMATE_SKILL_SELECT_TARGET then 
        if nil ~= self.targetWhenOver then
            self:SelectTarget(self.targetWhenOver)
            self.clearTargetWhenOverFunc()
        else
            self:SelectTarget(self:CalcDefaultTarget_())
        end
    end

    self.isStarted = true
end

function UltSkillUI:Over()
    if false == self.isStarted then return end

    if BattleConfig.ULTIMATE_SKILL_SELECT_TARGET then
        if nil ~= self.targetCur then
            self.targetWhenOver = self.targetCur
            self.targetWhenOver:AddEventListener(BattleConstants.EventType.TROOP_DIE, self.clearTargetWhenOverFunc)

            self:SelectTarget(nil)
        end
    end

    self.boxTroops:SetItemNum(0)

    for idx, troopEntity in pairs(self.troops) do
        troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_SP_CHANGED, self.refreshTroopFunc)
        troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_HP_CHANGED, self.refreshTroopFunc)
        troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_HP_MAX_CHANGED, self.modifyTroopHPMaxFunc)
        troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_BUFF_ADDED, self.refreshTroopFunc)
        troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_BUFF_REMOVED, self.refreshTroopFunc)
        troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_ENTER_ULTIMATE_SKILL_CASTING, self.refreshTroopFunc)
        troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_QUIT_ULTIMATE_SKILL_CASTING, self.refreshTroopFunc)
        troopEntity:RemoveEventListener(BattleConstants.EventType.TROOP_DIE, self.refreshTroopFunc)
    end

    self.troops = {}
    self.controllerSide = BattleConstants.TROOP_LOC_NONE

    self.ui:Hide()

    self.isStarted = false
end

function UltSkillUI:IsStarted()
    return self.isStarted
end

function UltSkillUI:RefreshTroop_(troopEntity, isInit)
    local idx = table.indexof(self.troops, troopEntity)
    local ui = self.boxTroops:GetItemControl(idx - 1)

    local troop = troopEntity:GetData()

    local btn = wolf.UnitUIMgr:GetUINode(ui, "btn")
    local imgCastEnable = wolf.UnitUIMgr:GetUINode(ui, "cast_enable")
    local lblSkillIntro = wolf.UnitUIMgr:GetUINode(ui, "skill_intro")

    local enabled = not troop.dead
    if  troop:HasBuffStatus(BattleConstants.BuffCmdStatusType.STUN) or
        troop:HasBuffStatus(BattleConstants.BuffCmdStatusType.SILENT) or
        troop:HasBuffStatus(BattleConstants.BuffCmdStatusType.CHAOS) or
        troop:HasBuffStatus(BattleConstants.BuffCmdStatusType.DISAPPEARED) or
        troop.sp < 100 or
        troop.casting
    then
        enabled = false
    end

    if enabled then
        imgCastEnable.fire = wolf.UnitUIMgr:GetUINode(imgCastEnable, "fire")
        if troopEntity:GetData().awake then
            imgCastEnable.fire:SetIndex(0)
        else
            imgCastEnable.fire:SetIndex(1)
        end

        imgCastEnable:RemoveAllAction()
        imgCastEnable:Show()
        local fadeIn = wolf.DoFadeIn:Create(0.2 * (255 - imgCastEnable:GetLocalAlpha()) / 255)
        imgCastEnable:RunAction(fadeIn)

        lblSkillIntro:SetTextStr("")
    
    else
        imgCastEnable:RemoveAllAction()
        local fadeOut = wolf.DoFadeOut:Create(0.2 * imgCastEnable:GetLocalAlpha() / 255)
        fadeOut:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
            imgCastEnable:Hide()
        end)
        imgCastEnable:RunAction(fadeOut)
    end

    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if true == self.isStarted and enabled then
            print("cast")
            print(troop.heroPic)
            if troop.heroPic == "guanyu"  then
                TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueUseSkill)
            end
            self:Cast(troop.loc)
        end
    end)
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Press, function()
        if not enabled then
            local size = UIHelper.CalcSizeRichText(Utils.GetString(troop.skillInfo.intro), 340)
            UIHelper.SetUISize(lblSkillIntro, size)
            lblSkillIntro:SetTextStr(troop.skillInfo.intro)
        end
    end)
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Release, function()
        lblSkillIntro:SetTextStr("")
    end)

    local heroPic = wolf.UnitUIMgr:GetUINode(btn, "panelHeroScale/clip/icon")
    heroPic:SetImageInfo(troop.heroPic)

    local qualFrame = wolf.UnitUIMgr:GetUINode(btn, "panelHeroScale/frame")
--    qualFrame:SetImageInfo("wujiang_pinzhi_" .. Utils.GetQuality(troop.aptitude))

    local progressSP = wolf.UnitUIMgr:GetUINode(btn, "sp_progress")
    local progressSPExternal = wolf.UnitUIMgr:GetUINode(btn, "sp_progress_external")
    local progressHP = wolf.UnitUIMgr:GetUINode(btn, "hp_progress")

    local imgLowHP = wolf.UnitUIMgr:GetUINode(btn, "low_hp")

    local lblCasting = wolf.UnitUIMgr:GetUINode(btn, "casting")

    if false == troop.dead then
        if true == isInit then
            progressSP:SetMaxNum(100)
            progressSP:SetCurNum(troop.sp, true)
            if troop.spMax - 100 > 0 then
                progressSPExternal:Show()
                progressSPExternal:SetMaxNum(troop.spMax - 100)
            else
                progressSPExternal:Hide()
            end
            progressSPExternal:SetCurNum(troop.sp - 100, true)
            progressHP:SetMaxNum(troop.hpMax)
            progressHP:SetCurNum(troop.hp, true)
        else
            if troop.spMax - 100 > 0 then
                progressSP:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
                progressSPExternal:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
                local spPre = progressSP:GetCurNum() + progressSPExternal:GetCurNum()
                if troop.sp > spPre then
                    progressSP:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function()
                        progressSP:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
                        progressSPExternal:SetCurNum(troop.sp - 100, false)
                    end)
                    progressSP:SetCurNum(troop.sp, false)
                else
                    progressSPExternal:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function()
                        progressSPExternal:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
                        progressSP:SetCurNum(troop.sp, false)
                    end)
                    progressSPExternal:SetCurNum(troop.sp - 100, false)
                end
            else
                progressSP:SetCurNum(troop.sp, false)
            end
            progressHP:SetCurNum(troop.hp, false)
        end

        if troop.hp / troop.hpMax < 0.2 then
            imgLowHP:Show()
        else
            imgLowHP:Hide()
        end

        if troop.casting then
            lblCasting:Show()
        else
            lblCasting:Hide()
        end

        btn:UseShader(ShaderType.null, true)
    
    else
        if true == isInit then
            progressSP:SetMaxNum(100)
            progressSP:SetCurNum(0, true)
            progressSPExternal:SetMaxNum(troop.spMax - 100)
            progressSPExternal:SetCurNum(0, true)
            progressHP:SetMaxNum(troop.hpMax)
            progressHP:SetCurNum(0, true)
        else
            progressSP:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            progressSPExternal:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
            progressSP:SetCurNum(0, false)
            progressSPExternal:SetCurNum(0, false)
            progressHP:SetCurNum(0, false)
        end

        imgLowHP:Hide()
        lblCasting:Hide()

        btn:UseShader(ShaderType.grey, true)
    end
end

function UltSkillUI:ModifyTroopHPMax_(troopEntity)
    local idx = table.indexof(self.troops, troopEntity)
    local ui = self.boxTroops:GetItemControl(idx - 1)

    local troop = troopEntity:GetData()

    local progressHP = wolf.UnitUIMgr:GetUINode(ui, "btn/hp_progress")

    local val = progressHP:GetCurNum()
    progressHP:SetMaxNum(troop.hpMax)
    progressHP:SetCurNum(val, true)
    progressHP:SetCurNum(troop.hp, false)
end

function UltSkillUI:SelectTarget(troopEntity)
    if troopEntity == self.targetCur then return end

    if nil ~= self.targetCur then
        self.targetCur:SelectAsUltimateSkillTarget(false)
        self.targetCur:RemoveEventListener(BattleConstants.EventType.TROOP_DIE, self.targetDieFunc)
    end

    self.targetCur = troopEntity

    if nil ~= self.targetCur then
        self.targetCur:SelectAsUltimateSkillTarget(true)
        self.targetCur:AddEventListener(BattleConstants.EventType.TROOP_DIE, self.targetDieFunc)
    end
end

function UltSkillUI:CalcDefaultTarget_()
--    local loc = BattleScheduler.battle.sidesInfo[1 - self.controllerSide].preAttacker
--    if BattleConstants.TROOP_LOC_NONE == loc then
--        if BattleConstants.Side.ATT == self.controllerSide then
--            loc = 9
--        elseif BattleConstants.Side.DEF == self.controllerSide then
--            loc = 0
--        end
--    else
--        loc = loc
--    end

--    local target
--    for i = 1, 6 do
--        loc = loc + 1
--        if BattleConstants.Side.ATT == self.controllerSide then
--            target = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(math.mod(loc - 10, 6) + 10)
--        elseif BattleConstants.Side.DEF == self.controllerSide then
--            target = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(math.mod(loc - 1, 6) + 1)
--        end
--        if nil ~= target and false == target:GetData().dead then
--            return target
--        end
--    end

    return nil
end

function UltSkillUI:Cast(skillerLoc)
--    if BattleConfig.ULTIMATE_SKILL_SELECT_TARGET and nil ~= self.targetCur then
--        local targets = {}
--        local troop = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(skillerLoc):GetData()

--        if BattleConstants.SkillTargetType.SINGLE == troop.skillInfo.targetType then
--            table.insert(targets, self.targetCur:GetLoc())
--        elseif BattleConstants.SkillTargetType.ROW == troop.skillInfo.targetType then
--            local row = BattleConfig.GetRow(self.targetCur:GetLoc())
--            if BattleConstants.SkillSelectType.ENEMIES == troop.skillInfo.selectType then
--                if BattleConstants.Side.ATT == self.controllerSide then 
--                    row = row + BattleConfig.ROW_COUNT
--                elseif BattleConstants.Side.DEF == self.controllerSide then
--                    row = row
--                end
--            end
--            for i = 0, 2 do
--                table.insert(targets, (row - 1) * BattleConfig.COLUMN_COUNT + i + 1)
--            end
--        end

--        for i = #targets, 1, -1 do
--            local troopEntity = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(targets[i])
--            if nil == troopEntity or true == troopEntity:GetData().dead then
--                table.remove(targets, i)
--            end 
--        end

--        BattleMgr.CastUltimateSkill(skillerLoc, targets)
--    else
--        BattleMgr.CastUltimateSkill(skillerLoc)
--    end

    BattleMgr.CastUltimateSkill(skillerLoc)
end

function UltSkillUI:GetGuideBtnForTroop(troopEntity)
    local idx = table.indexof(self.troops, troopEntity)
    if false == idx then return nil end
     
    local ui = self.boxTroops:GetItemControl(idx - 1)
    return wolf.UnitUIMgr:GetUINode(ui, "btn")
end

return UltSkillUI