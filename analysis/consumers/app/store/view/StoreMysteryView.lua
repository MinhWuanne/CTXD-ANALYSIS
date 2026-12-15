
local StoreMysteryView = class("StoreMysteryView")
local is_tip = true
local is_tip_hero = true
function StoreMysteryView:ctor(  )
    self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/mystery_store.layout",true)
    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    layout:Hide()

    local CheckRefresh = nil

    CheckRefresh =  function ( jump_hero,jump_equip )
        -- if (not is_tip and not is_tip_hero) then
        --     StoreMgr.TryToRefrshView()
        --     return
        -- end
        local lv = ValueModify.GetValue(ValueModify.type.player_lv)
        if lv > 50 then
            StoreMgr.TryToRefrshView(true)
            return
        end

        if not jump_hero and #self.heros > 0 and is_tip_hero then
            local tipStr = Utils.GenerateHtmlStr({"store_mystery_refresh_hero_tip", "new_common", 25})
            PageMgr.OpenView("src.app.common.view.UIDialogBox",
            Common.Pack("  ", tipStr, nil--[[txt2]], "san_slg_btn_common_ok", function ( ... )
                jump_hero = true
                CheckRefresh(jump_hero,jump_equip)
            end))
            local view = PageMgr.GetCurPage()
            local select_compent = wolf.UnitUIMgr:CreateUITemplate("item_select_tip", true)
            view:AddCompents(select_compent,cc.p(540,-150))
            local img_select = wolf.UnitUIMgr:GetUINode(select_compent, "btn_select_box/img_select")
            img_select:Hide()
            local btn_select_box = wolf.UnitUIMgr:GetUINode(select_compent, "btn_select_box")
            btn_select_box:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
                is_tip_hero = not is_tip_hero
                if not is_tip_hero then
                    img_select:Show()
                else
                    img_select:Hide()
                end
            end)
            return
        end

        if not jump_equip and #self.tip_items > 0 and is_tip then
            local tipStr = Utils.GenerateHtmlStr({"store_mystery_refresh_item_tip", "new_common", 25})
            PageMgr.OpenView("src.app.common.view.UIDialogBox",
            Common.Pack("  ", tipStr, nil--[[txt2]], "san_slg_btn_common_ok", function ( ... )
                jump_equip = true
                CheckRefresh(jump_hero,jump_equip)
            end))
            local view = PageMgr.GetCurPage()
            local select_compent = wolf.UnitUIMgr:CreateUITemplate("item_select_tip", true)
            view:AddCompents(select_compent,cc.p(540,-150))
            local img_select = wolf.UnitUIMgr:GetUINode(select_compent, "btn_select_box/img_select")
            img_select:Hide()
            local btn_select_box = wolf.UnitUIMgr:GetUINode(select_compent, "btn_select_box")
            btn_select_box:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
                is_tip = not is_tip
                if not is_tip then
                    img_select:Show()
                else
                    img_select:Hide()
                end
            end)
            return
        end
        StoreMgr.TryToRefrshView(true)
    end

    local btn_refresh = wolf.UnitUIMgr:GetUINode(layout, "panel_info/btn_refresh")
    UIbtn.MakeBtn(btn_refresh, "town_hall_info_10", function ( ... )
        CheckRefresh()
    end)
    self.played = false
    self.tip_timer = nil
    self.talk_idx = 0
end

function StoreMysteryView:Destory(  )
    if self.timer then
        if self.timer.TimerOver then
            self.timer:TimerOver()
        end
        self.timer = nil
    end
    if self.tip_timer then
        self.tip_timer:TimerOver()
        self.tip_timer = nil
    end

    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end


function StoreMysteryView:ShowItem( datas )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local count = #datas
    local item = nil
    local data = nil
    local panel = nil
    local is_add = false
    local quality = nil
    for i=1,6 do
        item = wolf.UnitUIMgr:GetUINode(layout, "item_mystery_"..i)
        is_add = false
        if i > count then
            item:Hide()
        else
            data = datas[i]
            quality = data.item.quality
            local type = data.item.type
            local ui = nil
            local cost = data.cost[1]
            if type ~= SanItemType.TYPE_HERO or SanItemType.TYPE_CHIP == type then
                wolf.UnitUIMgr:GetUINode(item, "panel_hero"):Hide()
                panel = wolf.UnitUIMgr:GetUINode(item, "panel_item")
                ui = wolf.UnitUIMgr:GetUINode(panel, "panel_item")
                local item = wolf.UnitUIMgr:GetUINode(ui, "item")
                UIicon.SetItem(item, UIicon.MysteryStroeItem(data.item))
                panel:Show()
            else
                wolf.UnitUIMgr:GetUINode(item, "panel_item"):Hide()
                panel = wolf.UnitUIMgr:GetUINode(item, "panel_hero")
                ui = wolf.UnitUIMgr:GetUINode(panel, "img_hero")
                panel:Show()
                local img_hero = wolf.UnitUIMgr:GetUINode(panel, "img_hero")
                Utils.SetHeroFrameAction(img_hero, data.item.heroInfo.pic)
                quality = data.item.heroInfo.aptitude
                if data.boughtTimes ~= data.maxTimes then
                    self.heros[#self.heros + 1] = i
                end
            end

            local img_buy_tip = wolf.UnitUIMgr:GetUINode(panel, "img_buy_tip")

            if data.maxTimes ~= 0 and data.boughtTimes == data.maxTimes then
                img_buy_tip:Show()
                ui:SetUIState(false)
                is_add = false
            else
                ui:SetUIState(true)
                img_buy_tip:Hide()
                is_add = true
            end

            local btn = wolf.UnitUIMgr:GetUINode(panel, "btn")
            btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
                if tonumber(cost.type) == 1 and tonumber(cost.itemId) == 0 then
                    CostLimitMgr.CostDiamond(CostLimitMgr.Type.BuyMysteriousProp, cost.num, function ( ... )
                       StoreMgr.TryToBuyItemByIndex(i)
                    end)
                else
                    StoreMgr.TryToBuyItemByIndex(i)
                end
            end)

            local label_tip = wolf.UnitUIMgr:GetUINode(panel, "label_tip")
            label_tip:Hide()

            if data.hasFriendShip then
                label_tip:SetTextStr("store_mystery_friendShip_tip")
                label_tip:SetTextTemplate("new_touxiang_tishi")
                label_tip:Show()
            end

            if data.inFormation then
                label_tip:SetTextStr("card_battle_allready")
                label_tip:SetTextTemplate("new_zhandou_3")
                label_tip:Show()

                if is_add then
                    self.tip_items[#self.tip_items + 1] = true
                end
            end

            if data.isMustNeed then
                label_tip:SetTextStr("store_mystery_urgent_tip")
                label_tip:SetTextTemplate("new_chengchi_caozuo2")
                label_tip:Show()
            end

            local img_chassis = wolf.UnitUIMgr:GetUINode(item, "img_chassis")
            self:SetChassisImg(img_chassis,quality)

            local name_texts = data.item.name
            if data.hasNum and data.maxNum then
                name_texts = name_texts.."  "..data.hasNum.."/"..data.maxNum
            end

            local label = wolf.UnitUIMgr:GetUINode(img_chassis, "img_name_bg/label")
            label:SetTextStr(name_texts)
            label:SetTextTemplate("new_" .. Utils.GetQuality(quality))
            item:Show()

            local img_icon = wolf.UnitUIMgr:GetUINode(img_chassis, "img_price_bg/img_icon")
            if cost.type ~= 1 then
                UIicon.SetIcon(img_icon, cost.type,cost.pic)
            else
                img_icon:SetImageFileInfo("Data/Art/UI_new/icon_item.plist")
                img_icon:SetImageInfo("icon_yuanbao")
                img_icon:SetImageScale(0.8)
            end

            
            local label = wolf.UnitUIMgr:GetUINode(img_chassis, "img_price_bg/label")
            label:SetTextStr(cost.num)
        end
    end

end

function StoreMysteryView:ShowStoreItem( evt,index )
    if not StoreMgr.dataMgr then
        StoreMgr.Over()
        return
    end

    local data = StoreMgr.GetStoreDataByIdx( index )
    local rewards = {data.itemInfo}
    Utils.ShowSimpleRewards( rewards )
    StoreMgr.LoadViewInfo()
end

function StoreMysteryView:ShowCurrencyByNum( data )
    data = data[1]
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local panel_info = wolf.UnitUIMgr:GetUINode(layout, "panel_info")
    local label_soul = wolf.UnitUIMgr:GetUINode(panel_info, "label_soul")
    UIHelper.SetUISize(label_soul, 184, label_soul:GetSize().y)
    if StoreMgr.curStoreType == StoreMgr.GetAllStoreType().HeroStarStore then
        label_soul:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("store_herostar_currency_tip"),data.num))
        wolf.UnitUIMgr:GetUINode(panel_info, "img_soul"):SetImageInfo("jiangxingbi")
    else
        label_soul:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("store_mystery_soul_tip"),data.num))
        wolf.UnitUIMgr:GetUINode(panel_info, "img_soul"):SetImageInfo("soul")
    end
end

function StoreMysteryView:RefreshViewByDatas( costDatas,count,data )
    local datas = data._data
    local res = datas.resource[1]
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local panel_info = wolf.UnitUIMgr:GetUINode(layout, "panel_info")
    local label_soul = wolf.UnitUIMgr:GetUINode(panel_info, "label_soul")
    UIHelper.SetUISize(label_soul, 184, label_soul:GetSize().y)
    if StoreMgr.curStoreType == StoreMgr.GetAllStoreType().HeroStarStore then
        label_soul:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("store_herostar_currency_tip"),res.num))
        wolf.UnitUIMgr:GetUINode(panel_info, "img_soul"):SetImageInfo("jiangxingbi")
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout/img_hero"):SetImageFileInfo("Data/Art/Creature/hero/zhenji.CreaExport/zhenji_character_data.creature_pack")
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout/img_hero"):SetImageInfo("default")
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout/img_hero"):SetLocalPos(cc.p(-350, -387))
    else
        label_soul:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("store_mystery_soul_tip"),res.num))
        wolf.UnitUIMgr:GetUINode(panel_info, "img_soul"):SetImageInfo("soul")
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout/img_hero"):SetImageFileInfo("Data/Art/Creature/hero/daqiao.CreaExport/daqiao_character_data.creature_pack")
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout/img_hero"):SetImageInfo("default")
        wolf.UnitUIMgr:GetUINode(self.ui, "Layout/img_hero"):SetLocalPos(cc.p(-495, -500))
    end
    --
    local btn_refresh = wolf.UnitUIMgr:GetUINode(layout, "panel_info/btn_refresh")
    if StoreMgr.curStoreType == StoreMgr.GetAllStoreType().HeroStarStore then
        btn_refresh:SetLocalPos(cc.p(119, 27))
        wolf.UnitUIMgr:GetUINode(panel_info, "label_free_time"):SetLocalPos(cc.p(73, 127))
    else
        btn_refresh:SetLocalPos(cc.p(202, 27))
        wolf.UnitUIMgr:GetUINode(panel_info, "label_free_time"):SetLocalPos(cc.p(13, 144))
    end

    local btn_add_soul = wolf.UnitUIMgr:GetUINode(panel_info, "btn_add_soul")
    btn_add_soul:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.BagItemInfo(res)))
    end)
    
    local label_value = wolf.UnitUIMgr:GetUINode(panel_info, "label_free_time/label_value")
    label_value:SetTextStr(datas.freeFreshTimes.."/"..datas.freeFreshMaxTimes)

    local label_time = wolf.UnitUIMgr:GetUINode(panel_info, "label_free_time/label_time")
    label_time:Hide()
    self.tip_items = {}
    self.heros = {}
    if datas.leftAddTime then

        if self.timer then
            self.timer:TimerOver()
            self.timer = nil
        end

        label_time:Show()
        self.timer = Utils.SetTextTimerUI( label_time,datas.leftAddTime,function ( ... )
            self.timer = nil
            StoreMgr.LoadViewInfo()
        end,{hours = true},"store_mystery_refresh_time_format_str") 
    end

    if StoreMgr.curStoreType == StoreMgr.GetAllStoreType().HeroStarStore then
        wolf.UnitUIMgr:GetUINode(panel_info, "label_fresh"):SetVisible(false)
    else
        wolf.UnitUIMgr:GetUINode(panel_info, "label_fresh"):SetVisible(true)
        local label_value = wolf.UnitUIMgr:GetUINode(panel_info, "label_fresh/label_value")
        label_value:SetTextStr(tostring(datas.leftCount))
    end

    local img_icon = wolf.UnitUIMgr:GetUINode(panel_info, "img_icon")

    local label_icon_value = wolf.UnitUIMgr:GetUINode(panel_info, "label_icon_value")
    
    local label_free_cost_tip = wolf.UnitUIMgr:GetUINode(panel_info, "label_free_cost_tip")
    if StoreMgr.curStoreType == StoreMgr.GetAllStoreType().HeroStarStore then
        img_icon:SetVisible(false)
        label_icon_value:SetVisible(false)
        label_free_cost_tip:SetVisible(false)
    else
        img_icon:SetVisible(true)
        label_icon_value:SetVisible(true)
        label_free_cost_tip:SetVisible(true)
        if datas.freeFreshTimes > 0 then
            label_free_cost_tip:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("draw_card_free_times_1").." "..datas.freeFreshTimes)
            label_free_cost_tip:Show()
            label_icon_value:Hide()
            img_icon:Hide()
        else
            label_free_cost_tip:Hide()
            if datas.freshCoin > 0 then
                img_icon:SetImageInfo("shuaxinling")
                label_icon_value:SetTextStr(datas.freshCoin.."/1")
                img_icon:SetImageScale(0.4)
            else
                label_icon_value:SetTextStr("20")
                img_icon:SetImageInfo("soul")
                img_icon:SetImageScale(0.4)
            end
            img_icon:Show()
            label_icon_value:Show()
        end
    end

    local lists = datas.items
    self:ShowItem(lists)
    layout:Show()
    if not self.played then
        self.played = true
        self:PlayAudioEffect()
    end
end

local tip_type = {charge = 1,refresh = 2,other = 3}
function StoreMysteryView:ShowTipsByIdx( statue,cost,text,cost_type,cost_data )
    Utils.DebugLog("Store","StoreMysteryView:ShowTipsByIdx")
    Utils.DebugLog("Store",statue)
    local btnStr = nil
    local tipStr = nil
    local title = "   " 
    local select_func = nil
    local select_tip = nil
    if statue == tip_type.charge then
        local data = StoreMgr.GetCostInfo()
        cost_data = cost_data or data
        -- local type = cost_type or data.type
        -- if type == 1 then
        --     tipStr =  Utils.GenerateHtmlStr({"san_slg_common_charge_tip", "new_common", 35})--
        -- else
        --     tipStr = Utils.GenerateHtmlStr({string.format(wolf.TranslateMgr:GetInstance():GetText("store_buy_charge_tip"),data.name), "new_common", 35})
        -- end

        -- PageMgr.OpenView("src.app.common.view.UIDialogMoney", Common.Pack(1, tipStr,type,cost_data))

        PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SacrificeRwdData(cost_data)))
        return
    elseif statue == tip_type.refresh then
        btnStr = wolf.TranslateMgr:GetInstance():GetText("town_hall_info_13")
        tipStr = Common.DialogBox_Str(
                "store_refresh_tip", 
                Common.DialogBox_pic(12, cost))
        title =  wolf.TranslateMgr:GetInstance():GetText("store_refresh_title")
        StoreMgr.ConfirmCal()
        return
    elseif statue == tip_type.other then
        btnStr = wolf.TranslateMgr:GetInstance():GetText("town_hall_button_info_3")
        tipStr =  Utils.GenerateHtmlStr({text or "san_slg_common_charge_tip", "new_common", 35})--
    else

        local lv = ValueModify.GetValue(ValueModify.type.player_lv)
        if lv > 50 then
            StoreMgr.ConfirmCal()
            return
        end

        btnStr = wolf.TranslateMgr:GetInstance():GetText("town_hall_button_info_3")
        tipStr = Common.DialogBox_Str(
                "store_tip_buy", 
                Common.DialogBox_pic(12, cost))
        if not StoreMgr.cost_type then
            select_func = function ( _select )
                StoreMgr.SetDefaultBuyType(_select)
            end
            select_tip = Utils.GenerateHtmlStr({"message_dialog_tip", "new_common2", 24})
        end
    end

    -- local msg_data = Common.DialogBox_Str(
    --             "hero_buy_skill_point", 
    --             Common.DialogBox_num(20),
    --             Common.DialogBox_pic(12, self.skills_info.cost))
    -- local str = string.format(Utils.GetString("hero_buy_skill_point_vip_limit"), 
    --                                         self.skills_info.vipLv, 
    --                                         self.skills_info.remainBuyTimes)
    -- local txt2 = Common.DialogBox_Str2(str)
    PageMgr.OpenView("src.app.common.view.UIDialogBox", 
        Common.Pack(title, tipStr, nil--[[txt2]], btnStr, StoreMgr.ConfirmCal,nil,nil,true,select_func,select_tip))--text_2, func_2, show_close,select_func,select_tip
end

function StoreMysteryView:ShowRefreshEffects( )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local idx = 0
    local unit = 0.2
    for i=1,6 do
        local item = wolf.UnitUIMgr:GetUINode(layout, "item_mystery_"..i)
        item:RemoveAllAction()
        item:SetLocalAlpha(0)
        -- if item:IsVisible() then
            
        -- end
        local fade_in = wolf.DoFadeIn:Create(1)
        local delay = wolf.DoDelayTime:Create(idx * unit)
        local action = wolf.DoSequence:Create(delay,fade_in)
        item:RunAction(action)
        idx = idx + 1
        item:Show()
    end

    
end


function StoreMysteryView:SetChassisImg( img_chassis,quality )
    local name = nil
    if not quality or quality == 1 then
        name = "shenmi_dizuo_bai"
    elseif quality == 2 then
        name = "shenmi_dizuo_lv"
    elseif quality == 3 then
        name = "shenmi_dizuo_lan"
    elseif quality == 4 then
        name = "shenmi_dizuo_zi"
    elseif quality == 5 then
        name = "shenmi_dizuo_cheng"
    elseif quality == 6 then
        name = "shenmi_dizuo_hong"
    else
        name = "shenmi_dizuo_bai"
    end
    img_chassis:SetImageInfo(name)
end

function StoreMysteryView:PlayTipEffect( justShow )

    self.talk_idx = self.talk_idx + 1
    if self.talk_idx > 3 then
        self.talk_idx = 1
    end

    local tip = nil
    if self.talk_idx < 3 then
        tip = Utils.CombinationRichText("store_mystery_buy_tip1",{temp = "new_common2_24",size = 24},
                Utils.CombinationRichText("store_mystery_buy_tip_text"..self.talk_idx,{temp = "new_ts1",size = 24})
                )
    else
        tip = Utils.CombinationRichText("store_mystery_buy_tip2",{temp = "new_common2_24",size = 24},
                Utils.CombinationRichText("store_mystery_buy_tip2_text1",{temp = "new_ts1",size = 24}),
                Utils.CombinationRichText("store_mystery_buy_tip2_text2",{temp = "new_ts1",size = 24})
                )
    end

    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    local panel_talk = wolf.UnitUIMgr:GetUINode(layout, "panel_talk")

    local rich = wolf.UnitUIMgr:GetUINode(layout, "panel_talk/rich")
    rich:SetTextStr(tip)

    panel_talk:RemoveAllAction()
    if not justShow then
        panel_talk:SetLocalAlpha(0)
    -- if item:IsVisible() then
        
    -- end
        local durtaion = 1.3
        local fade_in = wolf.DoFadeIn:Create(durtaion)
        panel_talk:RunAction(fade_in)
    else
        panel_talk:SetLocalAlpha(255)
    end 
    panel_talk:SetVisible(StoreMgr.curStoreType ~= StoreMgr.GetAllStoreType().HeroStarStore)
end

function StoreMysteryView:PlayAudioEffect(  )
    local idx = math.random(1,2)
    local name = "sore_mystery_enter"..idx
    AudioMgr.PlaySound(name)

    if self.tip_timer then
        self.tip_timer:TimerOver()
        self.tip_timer = nil
    end

    local durtaion = 6

    self.tip_timer = wolf.TimerMgr:GetInstance():CreateTimer(function ( ... )
        self:PlayTipEffect()
    end, durtaion, false)

    self:PlayTipEffect(true)
end


return StoreMysteryView
