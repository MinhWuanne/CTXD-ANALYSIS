local BattleQueueUI = class("BattleQueueUI")

function BattleQueueUI:ctor(panel, side)
    self.panel = panel
    self.side = side

    self.panel.lblTitle = wolf.UnitUIMgr:GetUINode(self.panel, "title_bg/title")
    if BattleConstants.Side.ATT == self.side then
        self.panel.lblTitle:SetTextStr("city_battle_att_queue")
    elseif BattleConstants.Side.DEF == self.side then
        self.panel.lblTitle:SetTextStr("city_battle_def_queue")
    end

    self.panel.box = wolf.UnitUIMgr:GetUINode(self.panel, "box")
    self.panel.box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) self:OnItemShow_(event) end)

    self.panel.lblPeace = wolf.UnitUIMgr:GetUINode(self.panel, "peace")
    if BattleConstants.Side.ATT == self.side then
        self.panel.lblPeace:SetTextStr("battle_queue_peace_att")
    elseif BattleConstants.Side.DEF == self.side then
        self.panel.lblPeace:SetTextStr("battle_queue_peace_def")
    end
    
    self.refreshFlag = false

    self.pageFetching = {}

    self.onQueueDataUpdatedFunc = function(sender, side, pageNo)
        if side == self.side then
            local idx = table.indexof(self.pageFetching, pageNo)
            if false ~= idx then
                table.remove(self.pageFetching, idx)
                local scrollVal = self.panel.box:GetCurScroll()
                DownloadMgr.DeleteAllDownload(self.playerPicDownloadType)
                self.panel.box:SetItemNum(BattleScheduler.queues[side].num)
                self.panel.box:SetCurScroll(scrollVal)
            end
        end
    end

    self.onQueueNumChangedFunc = function(sender, sides)
        if not BattleScheduler.battle:ControlBattleQueue() and false ~= table.indexof(sides, self.side) then
            self.pageFetching = {}
            self.refreshFlag = true
            self.panel.box:RefreshItem()
            self.refreshFlag = false
        end
    end

    self.playerPicDownloadType = "BattleQueueUI" .. tostring(self.side)

    self.panel:Hide()
end

function BattleQueueUI:Dispose()
    DownloadMgr.DeleteAllDownload(self.playerPicDownloadType)
    self.playerPicDownloadType = nil

    self.panel.box:RemoveEventLua(Evt.Evt_Core_UI_Box_Item_Show)

    self.panel = nil

    self.side = nil

    self.pageFetching = {}

    self.onQueueDataUpdatedFunc = nil
    self.onQueueNumChangedFunc = nil
end

function BattleQueueUI:Show()
    if self.panel:IsVisible() then return end

    BattleMgr.eventDispatcher:AddEventListener(BattleConstants.EventType.BATTLE_QUEUE_DATA_UPDATED, self.onQueueDataUpdatedFunc)
    BattleMgr.eventDispatcher:AddEventListener(BattleConstants.EventType.BATTLE_QUEUE_NUM_CHANGED, self.onQueueNumChangedFunc)

    self.panel:PlayShow()

    if nil ~= BattleScheduler.macroQueueScheduler and BattleConstants.BMCityState.FIGHT ~= BattleScheduler.macroQueueScheduler.cityState then
        self.panel.lblPeace:Show()
    
    else
        self.panel.lblPeace:Hide()

        BattleMgr.GetBattleQueue(self.side, 1)
        self.pageFetching = {1}
    end
end

function BattleQueueUI:Hide()
    if not self.panel:IsVisible() then return end

    BattleMgr.eventDispatcher:RemoveEventListener(BattleConstants.EventType.BATTLE_QUEUE_DATA_UPDATED, self.onQueueDataUpdatedFunc)
    BattleMgr.eventDispatcher:RemoveEventListener(BattleConstants.EventType.BATTLE_QUEUE_NUM_CHANGED, self.onQueueNumChangedFunc)
    
    DownloadMgr.DeleteAllDownload(self.playerPicDownloadType)
    self.panel.box:SetItemNum(0)

    self.panel:PlayHide()
end

function BattleQueueUI:IsShow()
    return self.panel:IsVisible()
end

function BattleQueueUI:OnItemShow_(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    local page = math.ceil((index + 1) / BattleConstants.BATTLE_QUEUE_NUM_PER_PAGE)

    local function Fetch()
        if false == table.indexof(self.pageFetching, page) then
            table.insert(self.pageFetching, page)
            BattleMgr.GetBattleQueue(self.side, page)
        end
    end

    if self.refreshFlag then
        Fetch()

    else
        local lblIndex = wolf.UnitUIMgr:GetUINode(ui, "idx")
        local lblNation = wolf.UnitUIMgr:GetUINode(ui, "nation")
        local uiPlayerPic = wolf.UnitUIMgr:GetUINode(ui, "player_pic")
        local lblPlayerLv = wolf.UnitUIMgr:GetUINode(ui, "player_lv")
        local lblPlayerName = wolf.UnitUIMgr:GetUINode(ui, "player_name")
        local lblChiefHeroName = wolf.UnitUIMgr:GetUINode(ui, "chief_hero_name")
        local lblState = wolf.UnitUIMgr:GetUINode(ui, "state")

        lblIndex:SetTextStr(tostring(index + 1))

        local army = BattleScheduler.queues[self.side].armies[index + 1]

        local function ShowArmyInfo()
            lblNation:Show()
            uiPlayerPic:Show()
            lblPlayerLv:Show()
            lblPlayerName:Show()
            lblChiefHeroName:Show()
            lblState:Show()

            lblNation:SetTextTemplate("new_" .. Utils.GetAreaType(army.forceId))
            if  BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) or
                BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType)
            then
                lblNation:SetTextStr(WXgghMgr.GetForceName(army.forceId))
            else
                lblNation:SetTextStr(Utils.GetSpecialAreaName(army.forceId))
            end
            DownloadMgr.DeleteDownloadPic(self.playerPicDownloadType, index)

            local data = {
                pic = army.playerPic,
                headframe = army.headframe
            }
            data = UIicon.RolePics(data)
            if "" ~= army.playerId then
                data.btn = true
                UIicon.SetItem(uiPlayerPic, data, function()
                    -- UIHelper.ShowPlayerHeroInfo(PlayerHeroInfoType.NORMAL, army.playerId)
                end)
                DownloadMgr.AddDownloadPic(self.playerPicDownloadType, data.pic, uiPlayerPic, index)
            else
                data.btn = false
                UIicon.SetItem(uiPlayerPic, data)
            end
            lblPlayerLv:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("hero_avatar_lv"),army.playerLv))
            lblPlayerName:SetTextStr(army.playerName)
            lblChiefHeroName:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("battle_army_info_2"),
                wolf.TranslateMgr:GetInstance():GetText(army.chiefHeroName)))

            if WTag.UNIT_FIGHT == army.state then
                lblState:SetTextTemplate("new_ts3")
                lblState:SetTextStr(Utils.GetRoleState(army.state))
            elseif WTag.UNIT_BATTLE == army.state then
                lblState:SetTextTemplate("new_ts2")
                lblState:SetTextStr(Utils.GetRoleState(army.state))
            else
                lblState:SetTextStr("")
            end
        end

        local function ShowArmyInfoFetching()
            lblNation:Hide()
            uiPlayerPic:Hide()
            lblPlayerLv:Hide()
            lblPlayerName:Hide()
            lblChiefHeroName:Hide()
            lblState:Hide()
        end

        if BattleScheduler.battle:ControlBattleQueue() then
            ShowArmyInfo()
    
        else
            if nil == army then
                ShowArmyInfoFetching()
                Fetch()
            else
                ShowArmyInfo()
            end
        end
    end
end

return BattleQueueUI