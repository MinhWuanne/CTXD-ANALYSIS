local OccupyCDUI = class("OccupyCDUI")

function OccupyCDUI:ctor(ui)
    self.ui = ui
    self.ui.uiPlayerPic = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_player_pic_with_cd/UI_player_pic")
    self.ui.progress = wolf.UnitUIMgr:GetUINode(self.ui, "Panel_player_pic_with_cd/Progress_cd")
    self.ui.lblPlayerName = wolf.UnitUIMgr:GetUINode(self.ui, "Label_player_name")
    self.ui.containerNation = wolf.UnitUIMgr:GetUINode(self.ui, "CommonContainer_nation")
    self.ui.lblCD = wolf.UnitUIMgr:GetUINode(self.ui, "Label_cd")

    self.cdTotal_ms = 0
    self.cdLeft_ms = 0
    self.cdLeft_s = 0

    self.isStarted = false
end

function OccupyCDUI:Dispose()
    self:Over()

    self.ui = nil
end

function OccupyCDUI:Start(cdTotal, cdLeft, playerInfo, callback)
    if true == self.isStarted then return end

    self.cdTotal_ms = cdTotal
    self.cdLeft_ms = cdLeft
    self.cdLeft_s = math.ceil(self.cdLeft_ms / 1000)

    local playerPic = UIicon.CreateItemData()
    playerPic.mode = 1
    playerPic.type = 9
    playerPic.pic = playerInfo.playerPic
    playerPic.btn = false
    UIicon.SetItem(self.ui.uiPlayerPic, playerPic)

    local forceName
    if  BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) or
        BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType)
    then
        forceName = WXgghMgr.GetForceName(playerInfo.forceId)
    else
        forceName = Utils.GetAliasByForceId(playerInfo.forceId)
    end
    self.ui.lblPlayerName:SetTextStr(Utils.GenerateHtmlStr(
        {forceName, "new_" .. Utils.GetAreaType(playerInfo.forceId) .. "3", 28},
        {" " .. playerInfo.playerName, "new_touxiang_caozuo", 28}))

    if  SanNation.WEI == playerInfo.forceId or
        SanNation.SHU == playerInfo.forceId or
        SanNation.WU == playerInfo.forceId
    then
        self.ui.containerNation:Show()
        self.ui.containerNation:SetIndex(playerInfo.forceId - 1)
    else
        self.ui.containerNation:Hide()
    end

    self.ui.progress:SetProgressTime(self.cdTotal_ms / 1000)
    self.ui.progress:SetMaxNum(self.cdTotal_ms)
    self.ui.progress:SetCurNum(self.cdTotal_ms - self.cdLeft_ms, true)
    self.ui.progress:SetCurNum(self.cdTotal_ms, false)

    if nil ~= callback then
        self.ui.progress:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, callback)
    end

    self.ui.lblCD:SetTextStr(tostring(self.cdLeft_s))

    self.ui:PlayShow()

    AudioMgr.PlayMusic(AudioMgr.MusicType.CountryWar)

    self.isStarted = true
end

function OccupyCDUI:Over()
    if false == self.isStarted then return end

    self.ui.progress:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)

    self.ui:PlayHide()

    AudioMgr.PlayMusic(AudioMgr.previous_music)

    self.isStarted = false
end

function OccupyCDUI:IsStarted()
    return self.isStarted
end

function OccupyCDUI:Update(delta)
    if false == self.isStarted then return end

    self.cdLeft_ms = self.cdLeft_ms - delta / BattleMgrCur.GetBattleRatio() * 1000
    if self.cdLeft_ms < 0 then self.cdLeft_ms = 0 end

    local cdLeft_s = math.ceil(self.cdLeft_ms / 1000)
    if cdLeft_s ~= self.cdLeft_s then
        self.ui.lblCD:SetTextStr(tostring(cdLeft_s))
        self.ui.lblCD:PlayUser(UIAct.user_0)
    end
    self.cdLeft_s = cdLeft_s
end

return OccupyCDUI