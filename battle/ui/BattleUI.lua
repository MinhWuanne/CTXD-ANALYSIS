BattleUI = BattleUI or {}

BattleUI.BATTLE_BUFFS_MAX_NUM = 7

function BattleUI.Start(layoutMain, battleType)
    BattleUI.layoutMain = layoutMain

    BattleUI.panelBattleInfo = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_battle_info/Panel_battle_info")
    BattleUI.panelBattleInfo.lblBattleName = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleInfo, "Label_name")
    BattleUI.panelBattleInfo.lblRoundIdx = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleInfo, "Label_round")
    BattleUI.panelBattleInfo.btnTerrain = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleInfo, "Btn_terrain")
    BattleUI.panelBattleInfo.btnTerrain.containerTerrain = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleInfo.btnTerrain, "Container_terrain")
    BattleUI.panelBattleInfo.lblExtraInfo = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleInfo, "Label_extra_info")
    BattleUI.panelBattleInfo:Hide()

    BattleUI.panelMacroInfo = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_battle_info/Panel_macro_info")
    BattleUI.panelMacroInfo.lblCityName = wolf.UnitUIMgr:GetUINode(BattleUI.panelMacroInfo, "info/city_name")
    BattleUI.panelMacroInfo.containerAttNum = wolf.UnitUIMgr:GetUINode(BattleUI.panelMacroInfo, "container_att_num")
    BattleUI.panelMacroInfo.containerDefNum = wolf.UnitUIMgr:GetUINode(BattleUI.panelMacroInfo, "container_def_num")
    BattleUI.panelMacroInfo:Hide()

    BattleUI.panelDuelTip = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_tips_t_c/Panel_duel_tip")
    BattleUI.panelDuelTip:Hide()

    BattleUI.imageWaiting = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_tips_t_c/Image_waiting")
    BattleUI.imageWaiting:Hide()

    BattleUI.panelTerrainTips = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_tips_t_c/Panel_terrain_tips")
    BattleUI.panelTerrainTips.containerTerrain = wolf.UnitUIMgr:GetUINode(BattleUI.panelTerrainTips, "Container_terrain")
    BattleUI.panelTerrainTips.lblTerrain = wolf.UnitUIMgr:GetUINode(BattleUI.panelTerrainTips, "Label_terrain")
    BattleUI.panelTerrainTips:Hide()

    BattleUI.panelMacroTargetTipAtt = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_tips_t_c/Panel_marco_tip_att")
    BattleUI.panelMacroTargetTipDef = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_tips_t_c/Panel_marco_tip_def")
    BattleUI.panelMacroTargetTipAtt:Hide()
    BattleUI.panelMacroTargetTipDef:Hide()
    BattleUI.hideMacroTargetTipDelayCalls = {}

    BattleUI.panelMacroPiece = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_tips_t_c/Panel_peace")
    BattleUI.panelMacroPiece:Hide()

    BattleUI.panelMacroTroopTip = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_tips_b_r/troop_tip")
    BattleUI.panelMacroTroopTip.lblText = wolf.UnitUIMgr:GetUINode(BattleUI.panelMacroTroopTip, "text")
    BattleUI.panelMacroTroopTip:Hide()

    BattleUI.panelSectionScore = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_battle_info/Panel_section_score")
    BattleUI.panelSectionScore.lblAtt = wolf.UnitUIMgr:GetUINode(BattleUI.panelSectionScore, "Label_att")
    BattleUI.panelSectionScore.lblDef = wolf.UnitUIMgr:GetUINode(BattleUI.panelSectionScore, "Label_def")
    BattleUI.panelSectionScore:Hide()

    BattleUI.panelPlayerAtt = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_player_att/Panel_player_att")
    BattleUI.panelPlayerDef = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_player_def/Panel_player_def")
    BattleUI.panelPlayerAtt.uiPlayerPic = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerAtt, "Panel_player_pic_with_hp/UI_pic")
    BattleUI.panelPlayerDef.uiPlayerPic = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerDef, "Panel_player_pic_with_hp/UI_pic")

    BattleUI.panelPlayerAtt.lblPlayerName = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerAtt, "Label_player_name")
    BattleUI.panelPlayerDef.lblPlayerName = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerDef, "Label_player_name")
    BattleUI.panelPlayerAtt.lblArmyInfo = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerAtt, "Label_army_info")
    BattleUI.panelPlayerDef.lblArmyInfo = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerDef, "Label_army_info")
    BattleUI.panelPlayerAtt.lblFightPower = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerAtt, "Label_fightpower")
    BattleUI.panelPlayerDef.lblFightPower = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerDef, "Label_fightpower")
    BattleUI.panelPlayerAtt.progressBarHP = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerAtt, "Panel_player_pic_with_hp/Panel_hp_scale/hp_progress")
    BattleUI.panelPlayerDef.progressBarHP = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerDef, "Panel_player_pic_with_hp/Panel_hp_scale/hp_progress")
    BattleUI.panelPlayerAtt.lblKillNum = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerAtt, "Label_kill_num")
    BattleUI.panelPlayerDef.lblKillNum = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerDef, "Label_kill_num")
    BattleUI.panelPlayerAtt.lblKillNum:Hide()
    BattleUI.panelPlayerDef.lblKillNum:Hide()
    
    BattleUI.panelPlayerAtt.boxBattleBuffs = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerAtt, "Box_buff_icons")
    BattleUI.panelPlayerDef.boxBattleBuffs = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerDef, "Box_buff_icons")
    local function SetBattleBuffItem(side, event)
        local item = event:GetData_object()
        local index = item:GetIndex() + 1
        local ui = item:GetUIControl()

        if nil == BattleScheduler.battle then
            ui:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
            ui:Hide()
        else
            local battleBuff
            if BattleConstants.Side.ATT == side then
                battleBuff = BattleScheduler.battle.sidesInfo[side].battleBuffs[index]
            elseif BattleConstants.Side.DEF == side then
                battleBuff = BattleScheduler.battle.sidesInfo[side].battleBuffs[BattleUI.BATTLE_BUFFS_MAX_NUM - index + 1]
            end
            if nil == battleBuff then
                ui:RemoveEventLua(Evt.Evt_Core_UI_PushButton_Click)
                ui:Hide()
            else
                local imgIcon =  wolf.UnitUIMgr:GetUINode(ui, "img")
                local lblStack = wolf.UnitUIMgr:GetUINode(ui, "stack")
                imgIcon:SetImageInfo(battleBuff.pic)
                if battleBuff.stack > 0 then
                    if battleBuff.isDeBuff then
                        lblStack:SetTextTemplate("new_zhandou_shuxing2")
                    else
                        lblStack:SetTextTemplate("new_zhandou_shuxing1")
                    end
                    lblStack:SetTextStr("x" .. battleBuff.stack)
                else
                    lblStack:SetTextStr("")
                end
                ui:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                    if BattleScheduler.battle then
                        BattleUI.ShowBattleBuffs(side)
                    end
                end)
                ui:Show()
            end
        end
    end
    BattleUI.panelPlayerAtt.boxBattleBuffs:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) SetBattleBuffItem(BattleConstants.Side.ATT, event) end)
    BattleUI.panelPlayerDef.boxBattleBuffs:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(event) SetBattleBuffItem(BattleConstants.Side.DEF, event) end)
    BattleUI.panelPlayerAtt.boxBattleBuffs:SetItemNum(BattleUI.BATTLE_BUFFS_MAX_NUM)
    BattleUI.panelPlayerDef.boxBattleBuffs:SetItemNum(BattleUI.BATTLE_BUFFS_MAX_NUM)
    BattleUI.panelPlayerAtt:Hide()
    BattleUI.panelPlayerDef:Hide()

    BattleUI.panelSkillAtt = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_skill_att/Panel_skill_att")
    BattleUI.panelSkillDef = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_skill_def/Panel_skill_def")
    BattleUI.panelSkillAtt:Hide()
    BattleUI.panelSkillDef:Hide()
    BattleUI.panelSkillBG = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_skill_bg/Image_bg")
    BattleUI.panelSkillBG:Hide()

    BattleUI.panelBattleEnd = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_ui_cc/Panel_battle_end")
    BattleUI.panelBattleEnd:Hide()

    BattleUI.PanelStartSolo = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_ui_cc/Panel_start_solo")
    BattleUI.PanelStartSolo:Hide()

    BattleUI.panelSoloAtt = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_ui_lc/Panel_solo_att")
    BattleUI.panelSoloDef = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_ui_rc/Panel_solo_def")
    BattleUI.panelSoloAtt.text = wolf.UnitUIMgr:GetUINode(BattleUI.panelSoloAtt, "Container_text")
    BattleUI.panelSoloDef.text = wolf.UnitUIMgr:GetUINode(BattleUI.panelSoloDef, "Container_text")
    BattleUI.panelSoloAtt:Hide()
    BattleUI.panelSoloDef:Hide()

    BattleUI.panelFightingTroopsAtt = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_ui_lc/Panel_fighting_troops_att")
    BattleUI.panelFightingTroopsDef = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_ui_rc/Panel_fighting_troops_def")
    BattleUI.panelFightingTroopsAtt:Hide()
    BattleUI.panelFightingTroopsDef:Hide()

    BattleUI.panel_troop_info = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_fight_info/panel_troop_info")

    BattleUI.panelBattleStart = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_fight_info/Panel_battle_start")
    BattleUI.panelBattleStart.panelAtt = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleStart, "Panel_att")
    BattleUI.panelBattleStart.panelDef = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleStart, "Panel_def")
    BattleUI.panelBattleStart.panelAtt.lblPlayerName = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleStart.panelAtt, "Label_player_name")
    BattleUI.panelBattleStart.panelAtt.lblArmyInfo = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleStart.panelAtt, "Label_army_info")
    BattleUI.panelBattleStart.panelAtt.uiPlayerPic = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleStart.panelAtt, "playerPic")
    BattleUI.panelBattleStart.panelDef.lblPlayerName = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleStart.panelDef, "Label_player_name")
    BattleUI.panelBattleStart.panelDef.lblArmyInfo = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleStart.panelDef, "Label_army_info")
    BattleUI.panelBattleStart.panelDef.uiPlayerPic = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleStart.panelDef, "playerPic")
    BattleUI.panelBattleStart:Hide()

    BattleUI.panelBattleNext = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_fight_info/Panel_battle_next")
    BattleUI.panelBattleNext.lblPlayerName = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleNext, "Label_player_name")
    BattleUI.panelBattleNext.lblArmyInfo = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleNext, "Label_army_info")
    BattleUI.panelBattleNext.uiPlayerPic = wolf.UnitUIMgr:GetUINode(BattleUI.panelBattleNext, "playerPic")
    BattleUI.panelBattleNext:Hide()

    BattleUI.panelSectionFinalScore = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_fight_info/Panel_section_final_score")
    BattleUI.panelSectionFinalScore:Hide()

    BattleUI.panelQueueAtt = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_army_queue_att/Panel_army_queue_att")
    BattleUI.panelQueueDef = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_army_queue_def/Panel_army_queue_def")
    BattleUI.queueAttUI = (require "src.app.battle.ui.BattleQueueUI").new(BattleUI.panelQueueAtt, BattleConstants.Side.ATT)
    BattleUI.queueDefUI = (require "src.app.battle.ui.BattleQueueUI").new(BattleUI.panelQueueDef, BattleConstants.Side.DEF)
    BattleUI.panelPlayerAtt.pnlQueueLen = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerAtt, "Panel_queue_len")
    BattleUI.panelPlayerAtt.pnlQueueLen.lblLen = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerAtt.pnlQueueLen, "Label")
    BattleUI.panelPlayerDef.pnlQueueLen = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerDef, "Panel_queue_len")
    BattleUI.panelPlayerDef.pnlQueueLen.lblLen = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerDef.pnlQueueLen, "Label")
    BattleUI.panelPlayerAtt.btnQueue = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerAtt, "Btn_queue")
    BattleUI.panelPlayerDef.btnQueue = wolf.UnitUIMgr:GetUINode(BattleUI.panelPlayerDef, "Btn_queue")
    BattleUI.panelPlayerAtt.btnQueue:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if not BattleUI.queueAttUI:IsShow() then
            BattleUI.ShowBattleQueue(BattleConstants.Side.ATT)
        else
            BattleUI.HideBattleQueue(BattleConstants.Side.ATT)
        end
    end)
    BattleUI.panelPlayerDef.btnQueue:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if not BattleUI.queueDefUI:IsShow() then
            BattleUI.ShowBattleQueue(BattleConstants.Side.DEF)
        else
            BattleUI.HideBattleQueue(BattleConstants.Side.DEF)
        end
    end)
    BattleUI.queueAttUI:Hide()
    BattleUI.queueDefUI:Hide()

    BattleUI.panelBuffsAtt = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_battle_buffs_att/Panel_battle_buffs_att")
    BattleUI.panelBuffsDef = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_battle_buffs_def/Panel_battle_buffs_def")
    BattleUI.buffsAttUI = (require "src.app.battle.ui.BattleBuffsUI").new(BattleUI.panelBuffsAtt, BattleConstants.Side.ATT)
    BattleUI.buffsDefUI = (require "src.app.battle.ui.BattleBuffsUI").new(BattleUI.panelBuffsDef, BattleConstants.Side.DEF)
    BattleUI.buffsAttUI:Hide()
    BattleUI.buffsAttUI:Hide()

    BattleUI.btnCloseSubUIs = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_close_sub_uis/Btn_close_sub_uis")
    BattleUI.btnCloseSubUIs:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        BattleUI.HideBattleQueue(BattleConstants.Side.ATT)
        BattleUI.HideBattleQueue(BattleConstants.Side.DEF)
        BattleUI.HideBattleBuffs(BattleConstants.Side.ATT)
        BattleUI.HideBattleBuffs(BattleConstants.Side.DEF)
        BattleUI.btnCloseSubUIs:Hide()
    end)
    BattleUI.btnCloseSubUIs:Hide()

    local pnlOccupyCD = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_occupy_cd/battle_occupy_cd")
    BattleUI.occupyCDUI = (require "src.app.battle.ui.OccupyCDUI").new(pnlOccupyCD)

    local pnlUltimateSkills = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_ultimate_skills/Panel_ultimate_skills")
    BattleUI.UltSkillUI = (require "src.app.battle.ui.UltSkillUI").new(pnlUltimateSkills)

    BattleUI.panelBlood = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_blood/Panel_blood")
    BattleUI.panelBlood:Hide()

    BattleUI.panelFrozen = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_frozen/Image")
    BattleUI.panelFrozen:Hide()

    BattleUI.panelDarkness = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_darkness/ColorMatte")
    BattleUI.panelDarkness:Hide()

    local function Back()
        if nil == BattleScheduler.battle or BattleScheduler.battle:CanQuit() then
            BattleMgr.Quit()
        else
            MessageInfo.ShowMsgError("battle_cannot_quit")
        end
    end
    -- Back = BattleUI.Test_

    BattleUI.panelOperation = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_operation/Panel_operation")
    BattleUI.panelOperation:Hide()

    BattleUI.panelOperation.containerAuto = wolf.UnitUIMgr:GetUINode(BattleUI.panelOperation, "Container_auto")
    local function SwitchAuto()
        BattleMgr.SwitchAutoBattle(BattleUI.UpdateAutoState)
    end
    BattleUI.panelOperation.containerAuto:GetControlByIndex(0):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SwitchAuto)
    BattleUI.panelOperation.containerAuto:GetControlByIndex(1):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SwitchAuto)
    BattleUI.panelOperation.containerAuto:GetControlByIndex(2):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        MessageInfo.ShowMsgError("battle_auto_limit")
    end)

    BattleUI.panelOperation.btnBack = wolf.UnitUIMgr:GetUINode(BattleUI.panelOperation, "Btn_back")
    BattleUI.panelOperation.btnBack:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Back)
--    BattleUI.panelOperation.btnBack:Hide()

    BattleUI.panelOperation.btnSurrender = wolf.UnitUIMgr:GetUINode(BattleUI.panelOperation, "Btn_surrender")
    BattleUI.panelOperation.btnSurrender:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if BattleScheduler.battle then
            PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                Common.Pack("", Common.DialogBox_Str("battle_surrender_confirm"), nil, nil, BattleMgr.Surrender, nil, BattleConstants.FUNCTION_NIL))
        else
            BattleMgr.Quit_()
        end
    end)
    BattleUI.panelOperation.btnSurrender:Hide()
    BattleUI.panelOperation.btnSurrender.lblText = wolf.UnitUIMgr:GetUINode(BattleUI.panelOperation.btnSurrender, "label")

    BattleUI.panelOperation.btnFinishImmediately = wolf.UnitUIMgr:GetUINode(BattleUI.panelOperation, "Btn_finish_immediately")
    BattleUI.panelOperation.btnFinishImmediately:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if BattleScheduler.battle then
            if BattleScheduler.battle:IsReplay() then
                BattleScheduler.finishingImmediately = true
            else
                BattleMgr.FinishBattleImmediately()
            end
        else
            BattleMgr.Quit_()
        end
    end)
    BattleUI.panelOperation.btnFinishImmediately:Hide()

    BattleUI.panelOperation.btnSwitchRatio = wolf.UnitUIMgr:GetUINode(BattleUI.panelOperation, "Btn_ratio")
    BattleUI.panelOperation.btnSwitchRatio.lblRatio = wolf.UnitUIMgr:GetUINode(BattleUI.panelOperation.btnSwitchRatio, "Label_ratio")
    BattleUI.panelOperation.btnSwitchRatio:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        BattleMgr.SwitchBattleRatioMagnification(function()
            BattleUI.panelOperation.btnSwitchRatio.lblRatio:SetTextStr("x" .. BattleScheduler.ratioMagnification)
        end)
    end)
    BattleUI.panelOperation.btnSwitchRatio:Hide()

    BattleUI.panelOperationMacro = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_operation/Panel_operation_macro")
    BattleUI.panelOperationMacro:Hide()
    BattleUI.panelOperationMacro.btnOrder = wolf.UnitUIMgr:GetUINode(BattleUI.panelOperationMacro, "Btn_order") 
    BattleUI.panelOperationMacro.btnOrder:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        -- WTokenMgr.ShowTokenMenu2(BattleUI.panelOperationMacro.btnOrder:GetWorldPos())
        WCardsMgr.ReqWithShow(BattleScheduler.macroQueueScheduler.cityId)
    end)

    BattleUI.panelOperationMacro.btnQueue = wolf.UnitUIMgr:GetUINode(BattleUI.panelOperationMacro, "Btn_queue")
    BattleUI.panelOperationMacro.btnQueue:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        BattleUI.ShowBattleQueue(BattleConstants.Side.ATT)
        BattleUI.ShowBattleQueue(BattleConstants.Side.DEF)
    end)

    BattleUI.panelOperationMacro.btnWatchBattle = wolf.UnitUIMgr:GetUINode(BattleUI.panelOperationMacro, "Btn_watch_battle")
    BattleUI.panelOperationMacro.btnWatchBattle:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        if BattleConstants.BMCityState.FIGHT ~= BattleScheduler.macroQueueScheduler.cityState then
            MessageInfo.ShowMsgError("city_battle_peace_msg")
        else
            local battleType
            if BattleConstants.BattleType.WorldMacro == BattleMgr.battleType then
                battleType = BattleConstants.BattleType.World
                RMsgMgr.LeaveWldGroup()
            elseif BattleConstants.BattleType.PreWarMacro == BattleMgr.battleType then
                battleType = BattleConstants.BattleType.PreWar
            elseif BattleConstants.BattleType.CrossWorldMacro == BattleMgr.battleType then
                battleType = BattleConstants.BattleType.CrossWorld
                CMsgMgr.LeaveWldGroup()
            elseif BattleConstants.BattleType.CrossExpeditionWorldMacro == BattleMgr.battleType then
                battleType = BattleConstants.BattleType.CrossExpeditionWorld
                EMsgMgr.LeaveWldGroup()
            elseif BattleConstants.BattleType.CrossConfrontationWorldMacro == BattleMgr.battleType then
                battleType = BattleConstants.BattleType.CrossConfrontationWorld
                CFTMsgMgr.AddHoldGroup()
            elseif BattleConstants.BattleType.AllStarGameWorldMacro == BattleMgr.battleType then
                battleType = BattleConstants.BattleType.AllStarGameWorld
                CFTMsgMgr.AddHoldGroup()
            end
            PageMgr.EnterScene("BattleScene", Common.Pack(BattleScheduler.macroQueueScheduler.battleId, nil, nil, battleType))
        end
    end)

    BattleUI.panelOperationMacro.btnBack = wolf.UnitUIMgr:GetUINode(BattleUI.panelOperationMacro, "Btn_back")
    BattleUI.panelOperationMacro.btnBack:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, Back)

    BattleUI.panelOperationMacro.containerAuto = wolf.UnitUIMgr:GetUINode(BattleUI.panelOperationMacro, "Container_auto")
    local function OpenAutoInMacro()
        MessageInfo.ShowMsgError("battle_macro_auto_enabled")
        BattleMgr.SwitchAutoBattle(BattleUI.UpdateAutoStateMacro)
    end
    BattleUI.panelOperationMacro.containerAuto:GetControlByIndex(1):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OpenAutoInMacro)
    BattleUI.panelOperationMacro.containerAuto:Hide()

    BattleUI.panelOperation.containerPause  = wolf.UnitUIMgr:GetUINode(BattleUI.panelOperation, "Container_pause")
    local function OpenPauseInBattle()
        BattleMgr.SwitchPauseState()
    end
    BattleUI.panelOperation.containerPause:GetControlByIndex(0):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OpenPauseInBattle)
    BattleUI.panelOperation.containerPause:GetControlByIndex(1):AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OpenPauseInBattle)
    BattleUI.panelOperation.containerPause:SetIndex(0)
    BattleUI.panelOperation.containerPause:Hide()
--    local networkBtn = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_operation/Panel_operation/Btn_Test1")
--    networkBtn:SetStatus(1)
--    networkBtn:AddEventLua(Evt.Evt_Core_UI_ToggleButton_0, function() BattleMgr.net = false ChatMgr.Trace("net off") end)
--    networkBtn:AddEventLua(Evt.Evt_Core_UI_ToggleButton_1, function() BattleMgr.net = true ChatMgr.Trace("net on") end)

--    local screenBtn = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_operation/Panel_operation/Btn_Test2")
--    screenBtn:SetStatus(1)
--    screenBtn:AddEventLua(Evt.Evt_Core_UI_ToggleButton_0, function() BattleMgr.isIn = false networkBtn:SetStatus(0) ChatMgr.Trace("screen off") end)
--    screenBtn:AddEventLua(Evt.Evt_Core_UI_ToggleButton_1, function() BattleMgr.isIn = true networkBtn:SetStatus(1) ChatMgr.Trace("screen on") BattleMgr.AppResume() end)
    
--    local winBtn = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_operation/Panel_operation/Btn_win")
--    winBtn:Hide()
--    if BattleConstants.BattleType.Fog == battleType then
--        winBtn:Show()
--        winBtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
--            ChatMgr.SendGMCommand("#qb " .. BattleScheduler.battle.battleId)
--            winBtn:Hide()
--        end)
--    else
--        winBtn:Hide()
--    end

--    winBtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BattleUI.Test_)

    BattleUI.pnlTotalDamage = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_total_damage/Panel_total_damage")
    BattleUI.pnlTotalDamage.progressDamage = wolf.UnitUIMgr:GetUINode(BattleUI.pnlTotalDamage, "damage")
    BattleUI.pnlTotalDamage:Hide()

    BattleUI.totalDamage = 0
    BattleUI.totalDamageSide = BattleConstants.Side.NULL
    BattleUI.hideTotalDamageDelay = -1                                                                                                                                                                                                                            

    BattleUI.imgHeroShow = wolf.UnitUIMgr:GetUINode(BattleUI.layoutMain, "Layout_hero_show/Panel_hero_show")
    BattleUI.imgHeroShow:Hide()
    
    BattleUI.UpdateBattleRatio_(nil, BattleMgrCur.GetBattleRatio())
    BattleMgrCur.eventDispatcher:AddEventListener(BattleConstants.EventType.BATTLE_RATIO_CHANGED, BattleUI.UpdateBattleRatio_)
    BattleMgrCur.eventDispatcher:AddEventListener(BattleConstants.EventType.BATTLE_PAUSE_CHANGED, BattleUI.UpdatePauseUI)
    BattleMgrCur.eventDispatcher:AddEventListener(BattleConstants.EventType.BATTLE_QUEUE_NUM_CHANGED, BattleUI.OnQueueNumChanged_)
    BattleMgrCur.eventDispatcher:AddEventListener(BattleConstants.EventType.BATTLE_MACRO_FORCE_MAP_CHANGED, BattleUI.OnMacroForceMapChanged_)
    BattleMgrCur.eventDispatcher:AddEventListener(BattleConstants.EventType.TROOP_INFO_RECVED, BattleUI.ShowTroopInfoView)
    BattleUI.SetUIByBattleType_(battleType)

--    BattleUI.panelOperationMacro.btnOrder:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, BattleUI.Test2_)

    BattleUI.panelBattleStart:AddEventLua(Evt.Evt_Core_UI_Show_Over, BattleMgr.CollectGarbage)
    BattleUI.panelBattleNext:AddEventLua(Evt.Evt_Core_UI_Show_Over, BattleMgr.CollectGarbage)
end

function BattleUI.SetUIByBattleType_(battleType)
    if BattleHelper.IsMacroBattleType(battleType) then
        BattleUI.panelMacroInfo:PlayShow()
        BattleUI.panelOperationMacro:PlayShow()

        BattleUI.DisableBattleQueueBtn()
    else
        BattleUI.panelBattleInfo:PlayShow()
        BattleUI.panelOperation:PlayShow()
    end

    if BattleConstants.BattleType.SimNew == battleType then
        BattleUI.panelOperation.containerPause:Show()
    end

end

function BattleUI.End()
    DownloadMgr.DeleteAllDownload("PlayerInfo")
    DownloadMgr.DeleteAllDownload("BattleStart")
    DownloadMgr.DeleteAllDownload("BattleNext")

    UICreature.Release("BattleSkill")

    BattleUI.panelBattleStart:RemoveEventLua(Evt.Evt_Core_UI_Show_Over)
    BattleUI.panelBattleNext:RemoveEventLua(Evt.Evt_Core_UI_Show_Over)

    BattleMgrCur.eventDispatcher:RemoveEventListener(BattleConstants.EventType.BATTLE_RATIO_CHANGED, BattleUI.UpdateBattleRatio_)
    BattleMgrCur.eventDispatcher:RemoveEventListener(BattleConstants.EventType.BATTLE_PAUSE_CHANGED, BattleUI.UpdatePauseUI)
    BattleMgrCur.eventDispatcher:RemoveEventListener(BattleConstants.EventType.BATTLE_QUEUE_NUM_CHANGED, BattleUI.OnQueueNumChanged_)
    BattleMgrCur.eventDispatcher:RemoveEventListener(BattleConstants.EventType.BATTLE_MACRO_FORCE_MAP_CHANGED, BattleUI.OnMacroForceMapChanged_)
    BattleMgrCur.eventDispatcher:RemoveEventListener(BattleConstants.EventType.TROOP_INFO_RECVED, BattleUI.ShowTroopInfoView)

    BattleUI.panelBattleInfo = nil
    BattleUI.panelMacroInfo = nil

    if nil ~= BattleUI.hideDuelTipDelaycall then
        DelayCallMgr.CancelDelayCall(BattleUI.hideDuelTipDelaycall)
        BattleUI.hideDuelTipDelaycall = nil
    end
    BattleUI.panelDuelTip = nil

    BattleUI.imageWaiting = nil

    BattleUI.panelTerrainTips = nil

    for side, delayCall in pairs(BattleUI.hideMacroTargetTipDelayCalls) do
        DelayCallMgr.CancelDelayCall(delayCall)
    end
    BattleUI.hideMacroTargetTipDelayCalls = nil
    BattleUI.panelMacroTargetTipAtt = nil
    BattleUI.panelMacroTargetTipDef = nil

    BattleUI.panelMacroPiece = nil

    if nil ~= BattleUI.hideMacroTroopTipDelayCall then
        DelayCallMgr.CancelDelayCall(BattleUI.hideMacroTroopTipDelayCall)
        BattleUI.hideMacroTroopTipDelayCall = nil
    end
    BattleUI.panelMacroTroopTip = nil

    BattleUI.panelSectionScore = nil

    BattleUI.panelPlayerAtt = nil
    BattleUI.panelPlayerDef = nil

    BattleUI.panelSkillAtt = nil
    BattleUI.panelSkillDef = nil
    BattleUI.panelSkillBG = nil

    BattleUI.panelBattleEnd = nil

    BattleUI.PanelStartSolo = nil

    BattleUI.panelSoloAtt = nil
    BattleUI.panelSoloDef = nil

    BattleUI.panelFightingTroopsAtt = nil
    BattleUI.panelFightingTroopsDef = nil

    BattleUI.panelBattleStart = nil
    BattleUI.panelBattleNext = nil
    BattleUI.panelSectionFinalScore = nil

    BattleUI.queueAttUI:Dispose()
    BattleUI.queueDefUI:Dispose()
    BattleUI.queueAttUI = nil
    BattleUI.queueDefUI = nil
    BattleUI.panelQueueAtt = nil
    BattleUI.panelQueueDef = nil

    BattleUI.buffsAttUI:Dispose()
    BattleUI.buffsDefUI:Dispose()
    BattleUI.buffsAttUI = nil
    BattleUI.buffsDefUI = nil
    BattleUI.panelBuffsAtt = nil
    BattleUI.panelBuffsDef = nil

    BattleUI.btnCloseSubUIs = nil

    BattleUI.UltSkillUI:Dispose()
    BattleUI.UltSkillUI = nil

    BattleUI.occupyCDUI:Dispose()
    BattleUI.occupyCDUI = nil

    BattleUI.panelBlood = nil
    BattleUI.panelFrozen:RemoveAllAction()
    BattleUI.panelFrozen = nil
    BattleUI.panelDarkness:RemoveAllAction()
    BattleUI.panelDarkness = nil

    BattleUI.panelOperation = nil
    BattleUI.panelOperationMacro = nil

    BattleUI.totalDamage = nil
    BattleUI.totalDamageSide = nil
    BattleUI.hideTotalDamageDelay = nil

    BattleUI.pnlTotalDamage = nil

    BattleUI.imgHeroShow = nil

    BattleUI.layoutMain = nil
end

function BattleUI.Update(delta)
    if BattleUI.occupyCDUI:IsStarted() then
        BattleUI.occupyCDUI:Update(delta)
    end
end

function BattleUI.UpdateBattleRatio_(_, ratio)
    BattleUI.panelSkillAtt:SetUpdateTimer(ratio)
    BattleUI.panelSkillDef:SetUpdateTimer(ratio)
end

function BattleUI.UpdatePauseUI( _,pause )
    print("BattleUI.UpdatePauseUI")
    print(tostring(pause))
    if pause then
        BattleUI.panelOperation.containerPause:SetIndex(1)
    else
        BattleUI.panelOperation.containerPause:SetIndex(0)
    end
end

function BattleUI.UpdateBattleInfo()
    BattleUI.panelBattleInfo:PlayShow()

    BattleUI.panelBattleInfo.lblBattleName:SetTextStr(BattleScheduler.battle.battleName)
    BattleUI.panelBattleInfo.btnTerrain.containerTerrain:SetIndex(BattleScheduler.battle.terrain - 1)

    if (BattleConstants.BattleType.BoundlessDungeon == BattleScheduler.battle.type or BattleConstants.BattleType.SuitsChapter == BattleScheduler.battle.type)
        and BattleMgr.extraInfo.boundlessDungeonLimit then
        BattleUI.panelBattleInfo.lblExtraInfo:SetTextStr(BattleMgr.extraInfo.boundlessDungeonLimit)
    else
        BattleUI.panelBattleInfo.lblExtraInfo:SetTextStr("")
    end

    BattleUI.panelTerrainTips.containerTerrain:SetIndex(BattleScheduler.battle.terrain - 1)
    BattleUI.panelTerrainTips.lblTerrain:SetTextStr(Utils.GetTerrainName(BattleScheduler.battle.terrain))

    BattleUI.panelBattleInfo.btnTerrain:AddEventLua(Evt.Evt_Core_UI_PushButton_Hold, function()
        BattleUI.panelTerrainTips:PlayShow()
    end)
    BattleUI.panelBattleInfo.btnTerrain:AddEventLua(Evt.Evt_Core_UI_PushButton_Release, function()
        BattleUI.panelTerrainTips:PlayHide()
    end)
end

function BattleUI.UpdateMacroInfo()
    BattleUI.panelMacroInfo:PlayShow()

    BattleUI.panelMacroInfo.lblCityName:SetTextStr(BattleScheduler.macroQueueScheduler.cityName)
end

function BattleUI.UpdatePlayerInfo(side)
    local panel = BattleUI.panelPlayerAtt
    if BattleConstants.Side.DEF == side then
        panel = BattleUI.panelPlayerDef
    end

    if BattleScheduler.battle.sidesInfo[side].name then
        local forceName
        if  BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) or
            BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType)
        then
            forceName = WXgghMgr.GetForceName(BattleScheduler.battle.sidesInfo[side].forceId)
        else
            forceName = Utils.GetSpecialAreaName(BattleScheduler.battle.sidesInfo[side].forceId)--Utils.GetAliasByForceId(BattleScheduler.battle.sidesInfo[side].forceId)
        end
        panel.lblPlayerName:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("battle_player_name"),
            wolf.TranslateMgr:GetInstance():GetText(forceName),
            wolf.TranslateMgr:GetInstance():GetText(BattleScheduler.battle.sidesInfo[side].name)))
        panel.lblPlayerName:SetTextTemplate("new_" .. Utils.GetAreaType(BattleScheduler.battle.sidesInfo[side].forceId))
        panel.lblArmyInfo:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("battle_army_info"),
            BattleScheduler.battle.sidesInfo[side].playerLv,
            wolf.TranslateMgr:GetInstance():GetText(BattleScheduler.battle.sidesInfo[side].chiefHeroName)))
        if BattleScheduler.battle:ShouldShowFightPower() then
            panel.lblFightPower:Show()
            panel.lblFightPower:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("battle_army_fightPower"),
                Utils.NumberFormat(BattleScheduler.battle.sidesInfo[side].fightPower)))
        else
            panel.lblFightPower:Hide()
        end

        DownloadMgr.DeleteDownloadPic("PlayerInfo", side + 1)

        local info = {
            pic = BattleScheduler.battle.sidesInfo[side].playerPic,
            headframe = BattleScheduler.battle.sidesInfo[side].headframe
        }

        UIicon.SetItem(panel.uiPlayerPic, UIicon.RolePics(info))
        DownloadMgr.AddDownloadPic("PlayerInfo", BattleScheduler.battle.sidesInfo[side].playerPic, panel.uiPlayerPic, side + 1)

--        wolf.UnitUIMgr:GetUINode(panel.uiPlayerPic, "item/common_hero/btn/qual"):Hide()
--        wolf.UnitUIMgr:GetUINode(panel.uiPlayerPic, "item/common_hero/btn/bg"):Hide()

        local hp = 0
        for _, troop in pairs(BattleMgrCur.GetTroopMgr().fightingTroops[side]) do
            hp = hp + troop:GetData().hp
        end

        panel.progressBarHP:SetMaxNum(BattleScheduler.battle.sidesInfo[side].hpMax)
        panel.progressBarHP:SetCurNum(hp, true)

--        panel:PlayShow()
    
    else
        panel:PlayHide()
    end
end

function BattleUI.ShowPlayersInfo()
    if BattleScheduler.battle.sidesInfo[BattleConstants.Side.ATT].name then
        BattleUI.panelPlayerAtt:PlayShow()
    end
    if BattleScheduler.battle.sidesInfo[BattleConstants.Side.DEF].name then
        BattleUI.panelPlayerDef:PlayShow()
    end
end

function BattleUI.UpdateBattleBuffs()
    BattleUI.panelPlayerAtt.boxBattleBuffs:RefreshItem()
    BattleUI.panelPlayerDef.boxBattleBuffs:RefreshItem()
end

function BattleUI.UpdateKillNums()
    local panel, killNum, killNumStr, killNumTemplate
    for _, side in pairs({BattleConstants.Side.ATT, BattleConstants.Side.DEF}) do
        if BattleConstants.Side.ATT == side then
            panel = BattleUI.panelPlayerAtt
        elseif BattleConstants.Side.DEF == side then
            panel = BattleUI.panelPlayerDef
        end

        killNum = BattleScheduler.battle.sidesInfo[side].killNum
        if killNum >= 2 then
            killNumStr = killNum .. wolf.TranslateMgr:GetInstance():GetText("battle_macro_kill_num")
            if killNum <= 3 then killNumTemplate = "new_green2"
            elseif killNum <= 5 then killNumTemplate = "new_blue2"
            elseif killNum <= 5 then killNumTemplate = "new_purple2"
            elseif killNum <= 8 then killNumTemplate = "new_purple2"
            elseif killNum <= 12 then killNumTemplate = "new_orange2"
            else killNumTemplate = "new_red2" end
    
            panel.lblKillNum:Show()
            panel.lblKillNum:SetTextTemplate(killNumTemplate)
            panel.lblKillNum:SetTextStr(killNumStr)
    
        else
            panel.lblKillNum:Hide()
        end
    end
end

function BattleUI.UpdateBackState()
    BattleUI.panelOperation.btnFinishImmediately:Hide()
    BattleUI.panelOperation.btnSurrender:Hide()
    BattleUI.panelOperation.btnBack:Hide()

    if BattleScheduler.battle:CanFinishImmediately() then
        BattleUI.panelOperation.btnFinishImmediately:Show()
    else
        local canSurrender, text = BattleScheduler.battle:CanSurrender()
        if canSurrender then
            BattleUI.panelOperation.btnSurrender:Show()
            BattleUI.panelOperation.btnSurrender.lblText:SetTextStr(text)
        else
            BattleUI.panelOperation.btnBack:Show()
            if BattleScheduler.battle:CanQuit() then
                BattleUI.panelOperation.btnBack:UseShader(ShaderType.null)
            else
                BattleUI.panelOperation.btnBack:UseShader(ShaderType.grey, true)
            end
        end
    end
end

function BattleUI.UpdateAutoState()
    if PlayerData.player_lv and PlayerData.player_lv >= 10 then
        if BattleScheduler.auto then
            BattleUI.panelOperation.containerAuto:SetIndex(0)
        else
            BattleUI.panelOperation.containerAuto:SetIndex(1)
        end
    else
        BattleUI.panelOperation.containerAuto:SetIndex(2)
    end 
end

function BattleUI.UpdateAutoStateMacro()
    if PlayerData.player_lv and PlayerData.player_lv >= BattleConfig.Level.AUTO_BATTLE_SWITCH and not BattleScheduler.auto then
        BattleUI.panelOperationMacro.containerAuto:SetIndex(1)
        BattleUI.panelOperationMacro.containerAuto:Show()
    else
        BattleUI.panelOperationMacro.containerAuto:SetIndex(0)
        BattleUI.panelOperationMacro.containerAuto:PlayHide()
    end
end

function BattleUI.UpdateRatioMagnificationState()
    if  BattleConstants.BattleType.ReplayFile == BattleScheduler.battle.type or
        (PlayerData.player_lv and PlayerData.player_lv >= BattleConfig.Level.BATTLE_RATIO_MAGNIFICATION_SWITCH and BattleScheduler.battle:CanSwitchRatioMagnification())
    then
        BattleUI.panelOperation.btnSwitchRatio:Show()
        BattleUI.panelOperation.btnSwitchRatio.lblRatio:SetTextStr("x" .. BattleScheduler.ratioMagnification)
    else
        BattleUI.panelOperation.btnSwitchRatio:Hide()
    end
end

function BattleUI.UpdateSectionScoreState()
    if BattleScheduler.battle:HasSection() then
        BattleUI.panelSectionScore:Show()
        BattleUI.panelSectionScore.lblAtt:SetTextStr(BattleScheduler.battle.attScore)
        BattleUI.panelSectionScore.lblDef:SetTextStr(BattleScheduler.battle.defScore)
    else
        BattleUI.panelSectionScore:Hide()
    end
end

function BattleUI.PlayBlood()
    BattleUI.panelBlood:Hide()
    BattleUI.panelBlood:Show()
    BattleUI.panelBlood:PlayHide()
end

function BattleUI.PlayFrozen(duration)
    BattleUI.panelFrozen:Hide()
    BattleUI.panelFrozen:PlayShow()

    BattleUI.panelFrozen:RemoveAllAction()
    local delay = wolf.DoDelayTime:Create(duration / BattleMgrCur.GetBattleRatio())
    delay:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        BattleUI.panelFrozen:PlayHide()
    end)
    BattleUI.panelFrozen:RunAction(delay)
end

function BattleUI.PlayDarkness(duration)
    BattleUI.panelDarkness:Hide()
    BattleUI.panelDarkness:PlayShow()

    BattleUI.panelDarkness:RemoveAllAction()
    local delay = wolf.DoDelayTime:Create(duration / BattleMgrCur.GetBattleRatio())
    delay:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        BattleUI.panelDarkness:PlayHide()
    end)
    BattleUI.panelDarkness:RunAction(delay)
end

function BattleUI.OnQueueNumChanged_(_, sides)
    for _, side in pairs(sides) do
        BattleUI.UpdateQueueNum(side)
    end
end

function BattleUI.UpdateQueueNum(side)
    local lbl = BattleUI.panelPlayerAtt.pnlQueueLen.lblLen
    if BattleConstants.Side.DEF == side then
        lbl = BattleUI.panelPlayerDef.pnlQueueLen.lblLen
    end

    lbl:SetTextStr(tostring(BattleScheduler.queues[side].num))
end

function BattleUI.DisableBattleQueueBtn()
    BattleUI.panelPlayerAtt.btnQueue:Hide()
    BattleUI.panelPlayerAtt.pnlQueueLen:Hide()
    BattleUI.panelPlayerDef.btnQueue:Hide()
    BattleUI.panelPlayerDef.pnlQueueLen:Hide()
end

function BattleUI.OnMacroForceMapChanged_(_, sides)
    for _, side in pairs(sides) do
        BattleUI.UpdateMacroForceMap(side)
    end
end

function BattleUI.UpdateMacroForceMap(side)
    local containerNum
    if BattleConstants.Side.ATT == side then
        containerNum = BattleUI.panelMacroInfo.containerAttNum
    elseif BattleConstants.Side.DEF == side then
        containerNum = BattleUI.panelMacroInfo.containerDefNum
    end

    if BattleConstants.BMCityState.FIGHT == BattleScheduler.macroQueueScheduler.cityState or BattleConstants.BMCityState.WAIT == BattleScheduler.macroQueueScheduler.cityState then
        containerNum:SetIndex(table.nums(BattleScheduler.macroQueueScheduler.forceMap[side].forces))
    else
        containerNum:SetIndex(0)
    end

    if 0 ~= containerNum:GetIndex() then
        local i = 1
        for force, num in pairs(BattleScheduler.macroQueueScheduler.forceMap[side].forces) do
            local imgCamp = wolf.UnitUIMgr:GetUINode(containerNum:GetCurControl(), "camp_" .. i)
            if  BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) or
                BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType)
            then
                Utils.GetNationAlias(imgCamp, force, WXgghMgr.GetForceName(force))
            else
                Utils.GetNationAlias(imgCamp, force)
            end
            local lblNum = wolf.UnitUIMgr:GetUINode(containerNum:GetCurControl(), "num_" .. i)
            lblNum:SetTextStr(num)
            i = i + 1
        end
    end
end

function BattleUI.ShowBattleQueue(side)
    if BattleConstants.Side.ATT == side then
        BattleUI.queueAttUI:Show()
    elseif BattleConstants.Side.DEF == side then
        BattleUI.queueDefUI:Show()
    end

    BattleUI.btnCloseSubUIs:Show()
end

function BattleUI.HideBattleQueue(side)
    if BattleConstants.Side.ATT == side then
        BattleUI.queueAttUI:Hide()
    elseif BattleConstants.Side.DEF == side then
        BattleUI.queueDefUI:Hide()
    end
end

function BattleUI.ShowBattleBuffs(side)
    if BattleConstants.Side.ATT == side then
        BattleUI.buffsAttUI:Show()
    elseif BattleConstants.Side.DEF == side then
        BattleUI.buffsDefUI:Show()
    end

    BattleUI.btnCloseSubUIs:Show()
end

function BattleUI.HideBattleBuffs(side)
    if BattleConstants.Side.ATT == side then
        BattleUI.buffsAttUI:Hide()
    elseif BattleConstants.Side.DEF == side then
        BattleUI.buffsDefUI:Hide()
    end
end

function BattleUI.PlayBattleStart(callback)
    local function SetUI(side)
        local ui = BattleUI.panelBattleStart.panelAtt
        if BattleConstants.Side.DEF == side then
            ui = BattleUI.panelBattleStart.panelDef
        end
        
        local forceName
        if  BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) or
            BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType)
        then
            forceName = WXgghMgr.GetForceName(BattleScheduler.battle.sidesInfo[side].forceId)
        else
            forceName = Utils.GetSpecialAreaName(BattleScheduler.battle.sidesInfo[side].forceId)--Utils.GetAliasByForceId(BattleScheduler.battle.sidesInfo[side].forceId)
        end
        ui.lblPlayerName:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("battle_player_name_2"),
            wolf.TranslateMgr:GetInstance():GetText(forceName),
            wolf.TranslateMgr:GetInstance():GetText(BattleScheduler.battle.sidesInfo[side].name)))
        ui.lblPlayerName:SetTextTemplate("new_" .. Utils.GetAreaType(BattleScheduler.battle.sidesInfo[side].forceId) .. "3")
        ui.lblArmyInfo:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("battle_army_info_2"),
            wolf.TranslateMgr:GetInstance():GetText(BattleScheduler.battle.sidesInfo[side].chiefHeroName)))

        DownloadMgr.DeleteDownloadPic("BattleStart", side + 1)
        local playerPic = UIicon.CreateItemData()
        playerPic.mode = 1
        playerPic.type = 9
        playerPic.pic = BattleScheduler.battle.sidesInfo[side].playerPic
        playerPic.btn = false
        UIicon.SetItem(ui.uiPlayerPic, playerPic)
        DownloadMgr.AddDownloadPic("BattleStart", BattleScheduler.battle.sidesInfo[side].playerPic, ui.uiPlayerPic, side + 1)
    end

    SetUI(BattleConstants.Side.ATT)
    SetUI(BattleConstants.Side.DEF)

    DelayCallMgr.DelayCall(AudioMgr.PlaySound, 0.2 * BattleMgrCur.GetBattleRatio(), AudioMgr.UISound.BeginFight)
    DelayCallMgr.DelayCall(function()
        BattleUI.panelBattleStart:PlayShow()
    end, 0.2 * BattleMgrCur.GetBattleRatio())
    DelayCallMgr.DelayCall(function()
        BattleUI.panelBattleStart:PlayHide()
        if nil ~= callback then callback() end
    end, 1.8 * BattleMgrCur.GetBattleRatio())

    BattleUI.ShowPlayersInfo()
end

function BattleUI.PlayBattleNext(side, callback)
    local forceName
    if  BattleHelper.IsCrossWorldBattleType(BattleMgr.battleType) or
        BattleHelper.IsCrossExpeditionWorldBattleType(BattleMgr.battleType)
    then
        forceName = WXgghMgr.GetForceName(BattleScheduler.battle.sidesInfo[side].forceId)
    else
        forceName = Utils.GetSpecialAreaName(BattleScheduler.battle.sidesInfo[side].forceId)--Utils.GetAliasByForceId(BattleScheduler.battle.sidesInfo[side].forceId)
    end
    BattleUI.panelBattleNext.lblPlayerName:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("battle_player_name_2"),
        wolf.TranslateMgr:GetInstance():GetText(forceName),
        wolf.TranslateMgr:GetInstance():GetText(BattleScheduler.battle.sidesInfo[side].name)))
    BattleUI.panelBattleNext.lblPlayerName:SetTextTemplate("new_" .. Utils.GetAreaType(BattleScheduler.battle.sidesInfo[side].forceId) .. "3")
    BattleUI.panelBattleNext.lblArmyInfo:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("battle_army_info_2"),
        wolf.TranslateMgr:GetInstance():GetText(BattleScheduler.battle.sidesInfo[side].chiefHeroName)))

    DownloadMgr.DeleteDownloadPic("BattleNext", 1)
    UIicon.SetItem(BattleUI.panelBattleNext.uiPlayerPic, playerPic)
    local playerPic = UIicon.CreateItemData()
    playerPic.mode = 1
    playerPic.type = 9
    playerPic.pic = BattleScheduler.battle.sidesInfo[side].playerPic
    playerPic.btn = false
    UIicon.SetItem(BattleUI.panelBattleNext.uiPlayerPic, playerPic)
    DownloadMgr.AddDownloadPic("BattleNext", BattleScheduler.battle.sidesInfo[side].playerPic, BattleUI.panelBattleNext.uiPlayerPic, 1)

    DelayCallMgr.DelayCall(function()
        if  BattleScheduler.battle:IsPvE() and BattleConstants.Side.ATT == side and
            nil == BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(7) and
            nil == BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(8) and
            nil == BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(9)
        then
            AudioMgr.PlayMusic(AudioMgr.MusicType.CountryWar, true)
        end
    end, 0.2 * BattleMgrCur.GetBattleRatio())
    DelayCallMgr.DelayCall(function()
        BattleUI.panelBattleNext:PlayShow()
    end, 0.2 * BattleMgrCur.GetBattleRatio())
    DelayCallMgr.DelayCall(function()
        BattleUI.panelBattleNext:PlayHide()
        if nil ~= callback then callback() end
    end, 1.8 * BattleMgrCur.GetBattleRatio())
end

function BattleUI.PlaySectionStart(callback)
    local msg = wolf.TranslateMgr:GetInstance():GetText("battle_section_" .. BattleScheduler.battle.section) .. wolf.TranslateMgr:GetInstance():GetText("battle_section_start")
    MessageInfo.ShowMsgImageSP(msg, function()
        if nil ~= BattleUI.layoutMain then
            if nil ~= callback then callback() end
        end
    end)

    BattleUI.ShowPlayersInfo()
end

function BattleUI.PlaySectionEnd(callback)
    local msg = BattleScheduler.battle.attScore .. " - " .. BattleScheduler.battle.defScore
    MessageInfo.ShowMsgImageSP(msg, function()
        if nil ~= BattleUI.layoutMain then
            if nil ~= callback then callback() end
        end
    end)
end

function BattleUI.PlaySectionFinalScore(callback)
    BattleUI.panelSectionScore.lblAtt:SetTextStr(BattleScheduler.battle.attScore)
    BattleUI.panelSectionScore.lblDef:SetTextStr(BattleScheduler.battle.defScore)

    local lblAttScore =  wolf.UnitUIMgr:GetUINode(BattleUI.panelSectionFinalScore, "Label_att")
    local lblDefScore =  wolf.UnitUIMgr:GetUINode(BattleUI.panelSectionFinalScore, "Label_def")
    lblAttScore:SetTextStr(BattleScheduler.battle.attScore)
    lblDefScore:SetTextStr(BattleScheduler.battle.defScore)

    BattleUI.panelSectionFinalScore:PlayShow()
    
    DelayCallMgr.DelayCall(function()
        BattleUI.panelSectionFinalScore:PlayHide()
        if nil ~= callback then callback() end
    end, 1.8 * BattleMgrCur.GetBattleRatio())
end

function BattleUI.PlayMaxRound(callback)
    MessageInfo.ShowMsgImageSP("battle_decisive_battle", function()
        if nil ~= BattleUI.layoutMain then
            if nil ~= callback then callback() end
        end
    end)
end

function BattleUI.OnTroopHPChanged(senderTroopEntity, hp, params)
    local side = senderTroopEntity:GetSide()

    local hp = 0
    for _, troop in pairs(BattleMgrCur.GetTroopMgr().fightingTroops[side]) do
        hp = hp + troop:GetData().hp
    end

    local progressBarHP = BattleUI.panelPlayerAtt.progressBarHP
    if BattleConstants.Side.DEF == side then
        progressBarHP = BattleUI.panelPlayerDef.progressBarHP
    end

    progressBarHP:SetCurNum(hp, false)

    if side == BattleUI.totalDamageSide and nil ~= params["damage"] then
        BattleUI.AddTotalDamgage_(params["damage"])
    end
end

function BattleUI.OnTroopDamageReduced(senderTroopEntity, damageReduced)
    if side == BattleUI.totalDamageSide then
        BattleUI.AddTotalDamgage_(damageReduced)
    end
end

function BattleUI.OnTroopHPMaxChanged(senderTroopEntity, deltaHPMax)
    local side = senderTroopEntity:GetSide()

    local progressBarHP = BattleUI.panelPlayerAtt.progressBarHP
    if BattleConstants.Side.DEF == side then
        progressBarHP = BattleUI.panelPlayerDef.progressBarHP
    end

    local val = progressBarHP:GetCurNum()
    progressBarHP:SetMaxNum(progressBarHP:GetMaxNum() + deltaHPMax)

    local hp = 0
    for _, troop in pairs(BattleMgrCur.GetTroopMgr().fightingTroops[side]) do
        hp = hp + troop:GetData().hp
    end

    progressBarHP:SetCurNum(val, true)
    progressBarHP:SetCurNum(hp, false)
end

function BattleUI.UpdateRoundIdx(idx)
    BattleUI.panelBattleInfo.lblRoundIdx:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("battle_round_idx") .. tostring(idx))
end

function BattleUI.PlaySkill(act, callback)
    local troop = BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(act.srcTroop):GetData()
    AudioMgr.PlaySound(troop.heroPic .. "-bishaji")

    if BattleScheduler.battle:ShouldPlaySkill() then
        ChatMgr.HideWidgetMini(true)

        local side = BattleConfig.GetSide(act.srcTroop)

        local ui = nil
        if BattleConstants.Side.ATT == side then
            ui = BattleUI.panelSkillAtt
        elseif BattleConstants.Side.DEF == side then
            ui = BattleUI.panelSkillDef
        end
  
        local lblName = wolf.UnitUIMgr:GetUINode(ui, "Image_hero_name/Label_name")
        lblName:SetTextStr(BattleMgrCur.GetTroopMgr():GetTroopEntityByLoc(act.srcTroop):GetData().heroName)
        
        local uiHero = wolf.UnitUIMgr:GetUINode(ui, "Image_hero")
        uiHero:SetUpdateTimer(1 / BattleMgrCur.GetBattleRatio())
        UICreature.Set("BattleSkill", uiHero, false, troop.champId, nil, BattleConstants.Side.ATT == side, nil, true)
--        UIPic.SetPic(wolf.UnitUIMgr:GetUINode(ui, "Image_hero"), PicType.hero, HeroConfig.GetName(troop.champId),  HeroConfig.GetPos(troop.champId), flipX, BattleConstants.Side.ATT == side)

        local lblSkillName = wolf.UnitUIMgr:GetUINode(ui, "Label_skill_name"):SetTextStr(act.skillName)

        local function OnOver()
            ChatMgr.ShowWidgetMini(true)

            local function OnHideOver()
                BattleUI.panelSkillBG:RemoveEventLua(Evt.Evt_Core_UI_Action_Over)
                BattleUI.panelSkillBG:RemoveEventLua(Evt.Evt_Core_UI_Action_Break)

                UICreature.Release("BattleSkill", wolf.UnitUIMgr:GetUINode(ui, "Image_hero"))
            end

            BattleUI.panelSkillBG:AddEventLua(Evt.Evt_Core_UI_Action_Over, OnHideOver)
            BattleUI.panelSkillBG:AddEventLua(Evt.Evt_Core_UI_Action_Break, OnHideOver)
            BattleUI.panelSkillBG:PlayHide()

            if nil ~= callback then callback() end
        end

        if BattleConstants.Side.ATT == side then
            DoAction.RunAction(ui, DoActionConfig.battleSkillAtt, false, {OnOver, BattleMgr.CollectGarbage})
        elseif BattleConstants.Side.DEF == side then
            DoAction.RunAction(ui, DoActionConfig.battleSkillDef, false, {OnOver, BattleMgr.CollectGarbage})
        end

        BattleUI.panelSkillBG:PlayShow()
    
    elseif nil ~= callback then callback() end
end

function BattleUI.ShowOccupyCD(cd, cdLeft, playerInfo, callback)
    BattleUI.occupyCDUI:Start(cd, cdLeft, playerInfo, callback)
end

function BattleUI.HideOccupyCD()
    BattleUI.occupyCDUI:Over()
end

function BattleUI.ShowPvEBattleResult(resultData)
    PageMgr.OpenMgr("BattleUIMgr", Common.Pack(nil, resultData))
end

function BattleUI.ShowWorldBattleResult(resultData, callback)
    PageMgr.OpenView("src.app.battle.ui.WorldBattleResultUI", Common.Pack(resultData, callback))
end

function BattleUI.ShowWorldDuelBattleResult(resultData)
    PageMgr.OpenMgr("BattleUIMgr", Common.Pack(nil, resultData))
end

function BattleUI.SetTotalDamageSide(side)
    BattleUI.totalDamageSide = side
end

function BattleUI.ResetTotalDamage()
    BattleUI.totalDamage = 0
    BattleUI.totalDamageSide = BattleConstants.Side.NULL

    if nil ~= BattleUI.hideTotalDamageDelay then
        DelayCallMgr.CancelDelayCall(BattleUI.hideTotalDamageDelay)
        BattleUI.hideTotalDamageDelay = nil
    end

    BattleUI.hideTotalDamageDelay = DelayCallMgr.DelayCall(function()
        BattleUI.hideTotalDamageDelay = nil
        BattleUI.pnlTotalDamage:PlayHide()
    end, 1)
end

function BattleUI.AddTotalDamgage_(damage)
    if nil ~= BattleUI.hideTotalDamageDelay then
        DelayCallMgr.CancelDelayCall(BattleUI.hideTotalDamageDelay)
        BattleUI.hideTotalDamageDelay = nil
    end

    BattleUI.pnlTotalDamage:PlayShow()

    BattleUI.totalDamage = BattleUI.totalDamage + damage

    BattleUI.pnlTotalDamage.progressDamage:SetMaxNum(BattleUI.totalDamage)
    BattleUI.pnlTotalDamage.progressDamage:SetCurNum(BattleUI.totalDamage - damage, true)
    BattleUI.pnlTotalDamage.progressDamage:SetCurNum(BattleUI.totalDamage, false)
    BattleUI.pnlTotalDamage.progressDamage:SetTextStr(tostring(math.floor(BattleUI.totalDamage)))
end

function BattleUI.ShowHeroUI(callback)
    BattleUI.imgHeroShow:Show()

    local function OnShowOver()
        BattleUI.imgHeroShow:RemoveEventLua(Evt.Evt_Core_UI_Action_Over)
        BattleUI.imgHeroShow:RemoveEventLua(Evt.Evt_Core_UI_Action_Break)

        BattleUI.imgHeroShow:Hide()
        if nil ~= callback then callback() end
    end

    BattleUI.imgHeroShow:AddEventLua(Evt.Evt_Core_UI_Action_Over, OnShowOver)
    BattleUI.imgHeroShow:AddEventLua(Evt.Evt_Core_UI_Action_Break, OnShowOver)
    BattleUI.imgHeroShow:PlayUser(UIAct.user_0)
end

function BattleUI.ShowDuelTip()
    if nil ~= BattleUI.hideDuelTipDelaycall then
        DelayCallMgr.CancelDelayCall(BattleUI.hideDuelTipDelaycall)
        BattleUI.hideDuelTipDelaycall = nil
    end

    BattleUI.panelDuelTip:Hide()
    BattleUI.panelDuelTip:Show()

    BattleUI.hideDuelTipDelaycall = DelayCallMgr.DelayCall(function()
        BattleUI.hideDuelTipDelaycall = nil
        BattleUI.panelDuelTip:PlayHide()
    end, 3)
end

---------------------------------------------------------------

function BattleUI.ShowMacroTargetTip(side)
    if nil ~= BattleUI.hideMacroTargetTipDelayCalls[side] then
        DelayCallMgr.CancelDelayCall(BattleUI.hideMacroTargetTipDelayCalls[side])
        BattleUI.hideMacroTargetTipDelayCalls[side] = nil
    end

    local ui
    if BattleConstants.Side.ATT == side then
        ui = BattleUI.panelMacroTargetTipAtt
    elseif BattleConstants.Side.DEF == side then
        ui = BattleUI.panelMacroTargetTipDef
    end

    ui:Hide()
    ui:PlayShow()

    BattleUI.hideMacroTargetTipDelayCalls[side] = DelayCallMgr.DelayCall(function()
        BattleUI.hideMacroTargetTipDelayCalls[side] = nil
        ui:PlayHide()
    end, 3)
end

function BattleUI.ShowMacroTroopInQueueTip(side, armyName, tip)
    if nil ~= BattleUI.hideMacroTroopTipDelayCall then
        DelayCallMgr.CancelDelayCall(BattleUI.hideMacroTroopTipDelayCall)
        BattleUI.hideMacroTroopTipDelayCall = nil
    end

    BattleUI.panelMacroTroopTip:Hide()
    BattleUI.panelMacroTroopTip.lblText:SetTextStr(Utils.GenerateHtmlStr({armyName, "new_common2_24"}, {"hero_formation_army", "new_common2_24"}, {tip, "new_common2_24"}))
    BattleUI.panelMacroTroopTip:PlayShow()

    BattleUI.hideMacroTroopTipDelayCall = DelayCallMgr.DelayCall(function() BattleUI.panelMacroTroopTip:PlayHide() end, 2)
end

function BattleUI.ShowMacroTroopInQueueFromWaitEffect(id)
    local fromPos = WHandMgr.GetArmyWolrdPos(id)

    local rect = BattleUI.panelOperationMacro.btnQueue:GetAABBRect()
    local toPos = cc.pAdd(cc.p(rect.x, rect.y), cc.p(rect.w / 2, rect.h / 2))


    local particle = display.newParticle()
    particle:SetFileInfo("Data/Art/Particle/jinglian.particle")
    particle:SetParticle("jinglian")

    display.getRootTop():AddChild(particle)
    particle:SetWorldPos(fromPos)

    local move = wolf.DoMoveTo:Create(0.7, display.getRootTop():PosWorld2Local(toPos))
    move:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        particle:StopSystem()
    end)
    local delay = wolf.DoDelayTime:Create(1)
    delay:AddEventLua(Evt.Evt_Core_DoAction_Over, function()
        particle:LeaveParent()
        particle:UnActive()
    end)
    local sequence = wolf.DoSequence:Create(move, delay)
    particle:RunAction(sequence)
end

function BattleUI.ShowMacroPieceTip()
    BattleUI.panelMacroPiece:PlayShow()
end

function BattleUI.HideMacroPieceTip()
    BattleUI.panelMacroPiece:PlayHide()
end

---------------------------------------------------------------

function BattleUI.HideMacroUI()
    BattleUI.panelOperationMacro:PlayHide()
    ChatMgr.HideWidgetMini(true)
end

function BattleUI.ShowMacroUI()
    BattleUI.panelOperationMacro:PlayShow()
    ChatMgr.ShowWidgetMini(true)
end

---------------------------------------------------------------

function BattleUI.ShowWaiting()
    BattleUI.imageWaiting:PlayShow()
end

function BattleUI.HideWaiting()
    BattleUI.imageWaiting:PlayHide()
end

---------------------------------------------------------------

function BattleUI.PlaySolo(act, callback)
    local funcChain = FuncChainMgr.GetFuncChain()
    funcChain:PushFuncsCallbackFixed({BattleStage.ShowModal}, {BattleUI.ShowDeliverSolo_, act})
    funcChain:PushDelay(0.4)
    funcChain:PushFunc(BattleUI.ShowReceiveSolo_, act)
    funcChain:PushDelay(0.4)
    funcChain:PushFunc(BattleUI.ShowSoloStart_)
    funcChain:PushDelay(0.8)
    funcChain:PushFunc(BattleUI.HideSolo_)
    funcChain:Run(callback)
end

function BattleUI.ShowDeliverSolo_(act, callback)
    local ui = BattleUI.panelSoloAtt
    if BattleConstants.Side.DEF == BattleConfig.GetSide(act.srcTroop) then
        ui = BattleUI.panelSoloDef
    end

    ui.text:SetIndex(0)

    local function Func()
        ui:RemoveEventLua(Evt.Evt_Core_UI_Show_Over)
        ui:RemoveEventLua(Evt.Evt_Core_UI_Show_Break)
        if nil ~= callback then callback() end
    end
    ui:AddEventLua(Evt.Evt_Core_UI_Show_Over, Func)
    ui:AddEventLua(Evt.Evt_Core_UI_Show_Break, Func)
    ui:Hide()
    ui:PlayShow()
end

function BattleUI.ShowReceiveSolo_(act, callback)
    local ui = BattleUI.panelSoloDef
    if BattleConstants.Side.ATT == BattleConfig.GetSide(act.targetTroop) then
        ui = BattleUI.panelSoloAtt
    end

    ui.text:SetIndex(1)

    local function Func()
        ui:RemoveEventLua(Evt.Evt_Core_UI_Show_Over)
        ui:RemoveEventLua(Evt.Evt_Core_UI_Show_Break)
        if nil ~= callback then callback() end
    end
    ui:AddEventLua(Evt.Evt_Core_UI_Show_Over, Func)
    ui:AddEventLua(Evt.Evt_Core_UI_Show_Break, Func)
    ui:Hide()
    ui:PlayShow()
end

function BattleUI.ShowSoloStart_(callback)
    local function Func()
        BattleUI.PanelStartSolo:RemoveEventLua(Evt.Evt_Core_UI_Show_Over)
        BattleUI.PanelStartSolo:RemoveEventLua(Evt.Evt_Core_UI_Show_Break)
        if nil ~= callback then callback() end
    end
    BattleUI.PanelStartSolo:AddEventLua(Evt.Evt_Core_UI_Show_Over, Func)
    BattleUI.PanelStartSolo:AddEventLua(Evt.Evt_Core_UI_Show_Break, Func)
    BattleUI.PanelStartSolo:Hide()
    BattleUI.PanelStartSolo:PlayShow()
end

function BattleUI.HideSolo_(callback)
    BattleUI.panelSoloAtt:PlayHide()
    BattleUI.panelSoloDef:PlayHide()

    local function HideStartSolo()
        local function Func()
            BattleUI.PanelStartSolo:RemoveEventLua(Evt.Evt_Core_UI_Hide_Over)
            BattleUI.PanelStartSolo:RemoveEventLua(Evt.Evt_Core_UI_Hide_Break)
            if nil ~= callback then callback() end
        end
        BattleUI.PanelStartSolo:AddEventLua(Evt.Evt_Core_UI_Hide_Over, Func)
        BattleUI.PanelStartSolo:AddEventLua(Evt.Evt_Core_UI_Hide_Break, Func)
        BattleUI.PanelStartSolo:Show()
        BattleUI.PanelStartSolo:PlayHide()

        BattleStage.HideModal()
    end

    DelayCallMgr.DelayCall(HideStartSolo, 0.2)
end

function BattleUI.Test_()
    BattleMgr.net = false

    for _, troopEntity in pairs(BattleMgrCur.troopMgr:GetAllTroopEntities()) do
        troopEntity:GetDisplay():PlayEffectsForPartsByConfig(SkillEffectTable.skill[BattleConstants.SkillId.BAI_HU_HU_SHEN].shielderForOther)
    end
end

function BattleUI.Test2_()
    BattleUI.ShowMacroTroopInQueueFromWaitEffect(0)
end

function BattleUI.ShowTroopInfoView( _,data )
   PageMgr.OpenView("src.app.battlesimEnter.view.BattleSimTroopAttrView",{data},{BattleUI.panel_troop_info})
end
