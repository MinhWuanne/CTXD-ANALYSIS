
local StoreDialogView = class("StoreDialogView",require("src.app.common.view.UIDialogNew"))

function StoreDialogView:ctor( item_func )
	self.ui = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/store_dialog.layout")
	wolf.UnitUIMgr:GetInstance():ShowUI(self.ui)
    self.item_func = item_func
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout")
    layout:Hide()
    local box = wolf.UnitUIMgr:GetUINode(layout, "panel_content/panel_item/box_item")
    box:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function ( event )
        self:ShowStoreItem(event)
    end)

    local btn_left = wolf.UnitUIMgr:GetUINode(layout, "panel_content/panel_left_btn/btn")
    local btn_right = wolf.UnitUIMgr:GetUINode(layout, "panel_content/panel_right_btn/btn")

    UIHelper.SetBoxLRBtnActive(btn_left, btn_right, box, 160)

    local btn_refresh = wolf.UnitUIMgr:GetUINode(layout, "panel_content/img_bottom_tips_bg/btn_refresh")
	UIbtn.MakeBtn(btn_refresh, "town_hall_info_10", StoreMgr.TryToRefrshView)
    btn_refresh:Hide()
    self.super.ctor(self,DialogType.tishi)
    StoreMgr.view = self
end

function StoreDialogView:Start( type )
	local panel_content = wolf.UnitUIMgr:GetUINode(self.ui, "Layout/panel_content")
	self.panel_content = panel_content
	local title = "store_type_name_"..type
    self.super.Start(self, self.panel_content, title, nil, nil, false, nil)
end

function StoreDialogView:Over(  )
    self.super.Over(self)
end

function StoreDialogView:Destory(  )
    wolf.UnitUIMgr:GetInstance():RemoveUI(self.ui)
end

function StoreDialogView:OnHideOver(  )
    self:Destory()
	StoreMgr.Over()
end

function StoreDialogView:ShowStoreItem( event,index )

    local idx = nil
    local ui = nil
    local box = wolf.UnitUIMgr:GetUINode(self.panel_content, "panel_item/box_item")

    

    if event then
        local item = event:GetData_object()
        idx = item:GetIndex()
        ui = item:GetUIControl()
    elseif index then
        idx = index - 1
        local item = box:GetItemControl(idx)
        ui = item
        MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("store_buy_suc_tip"))
    end

    local data = StoreMgr.GetStoreDataByIdx(idx + 1)

    if self.item_func then
        self.item_func(idx,data,ui,self)
        return
    end

    if not data then
        ui:Hide()
        return
    end

    local itemInfo = data.itemInfo

    local buyInfo = data.buyInfo
    local boxImagName,boxBgName,nameBgName = self:GetQualityBoxImg(itemInfo.quality)
    local img_box_bg = wolf.UnitUIMgr:GetUINode(ui, "img_icon_bg")
    -- img_box_bg:SetImageInfo(boxBgName)

    local img_icon_box_bg = wolf.UnitUIMgr:GetUINode(img_box_bg, "img_icon_box_bg")
    img_icon_box_bg:SetImageInfo(boxBgName)

    local develop = (itemInfo.type == SanItemType.TYPE_MATERIAL or itemInfo.type == SanItemType.TYPE_CHIP)

    local img_name_bg = wolf.UnitUIMgr:GetUINode(img_box_bg, "img_name_bg")
    img_name_bg:SetImageInfo(nameBgName)

    local label_name = wolf.UnitUIMgr:GetUINode(img_name_bg, "label_name")
    label_name:SetTextStr(itemInfo.name.."X"..itemInfo.num)
    Utils.UpdateFontColorByQuality(label_name, itemInfo["quality"], "ui_")

    local item = wolf.UnitUIMgr:GetUINode(img_box_bg, "item")
    UIicon.SetItem(item,UIicon.StoreItem(itemInfo))

    local img_dot = wolf.UnitUIMgr:GetUINode(img_box_bg, "img_tip_halo")

    if develop then
        img_dot:Show()
    else
        img_dot:Hide()
    end

    local img_tips_bg = wolf.UnitUIMgr:GetUINode(img_box_bg,"img_tips_bg")
    img_tips_bg:Show()
    local label_tip = wolf.UnitUIMgr:GetUINode(img_tips_bg,"rich_tips")

    local tips = nil

    if itemInfo.pass then

        local textType = "ui_number_yellow"
        local left = itemInfo.maxTimes - itemInfo.boughtTimes
        if left == 0 then
            textType = "ui_number_red"
        end

        tips = Utils.GenerateHtmlStr(
            {"store_buy_tips_2", "ui_content_special", 23},
            {"  "..(itemInfo.maxTimes - itemInfo.boughtTimes).."/"..itemInfo.maxTimes, textType, 23}
        )

        if itemInfo.maxTimes == 0 then
            img_tips_bg:Hide()
        elseif itemInfo.isShowTimesTip then
            img_tips_bg:Show()
        elseif not itemInfo.isShowTimesTip then
            img_tips_bg:Hide()
        end

    else
        tips = Utils.GenerateHtmlStr(
            {itemInfo.limit, "ui_content_special3", 23}
        )
    end
        
    local img_buy_tip = wolf.UnitUIMgr:GetUINode(img_box_bg, "img_buy_tip")
    if itemInfo.maxTimes ~= 0 and itemInfo.boughtTimes == itemInfo.maxTimes then
        local label = wolf.UnitUIMgr:GetUINode(img_buy_tip, "panel_label/label")
        label:SetTextStr(wolf.TranslateMgr:GetInstance():GetText("store_buy"))
        img_buy_tip:Show()

        if not event then
            self:ShowBoughtAction(img_buy_tip)
        end
        img_dot:Hide()
    else
        img_buy_tip:Hide()
    end

    label_tip:SetTextStr(tips)
    local img_diamond = wolf.UnitUIMgr:GetUINode(img_box_bg,"img_diamond_bg/img_diamond")
    UIicon.SetIcon(img_diamond, buyInfo.type)
    local label = wolf.UnitUIMgr:GetUINode(img_box_bg,"img_diamond_bg/label")
    label:SetTextStr(tostring(buyInfo.num))

    -- local btn = wolf.UnitUIMgr:GetUINode(ui,"btn_item")
    local data = clone(itemInfo)
    data.price = buyInfo.num
    local ret = UIInfoTip.RegisterItemInfo( ui,200,"click",data,function ( ... )
             StoreMgr.TryToBuyItemByIndex(idx + 1)
        end )

    local function BoxChangeScroll(event)

    end
    box:GetScroll():SendEvtWhenChange()
    box:GetScroll():AddEventLua(Evt.Evt_Core_UI_Scroll_Change_Timer, BoxChangeScroll)
end

function StoreDialogView:CenterScaleTo( target,scale,durtion,_pos )
    
    if not target then
        return
    end
    local cur_scale = target:GetLocalScale()
    local pos = target:GetLocalPos()
    local size = target:GetSize()
    -- local centerPos = cc.p(0,0)
    local scaleSize = {}
    scaleSize.x = size.x  * (cur_scale.x - scale)
    scaleSize.y = size.y  * (cur_scale.y - scale)

    local target_pos = cc.p(0,0)
    target_pos.x = pos.x - scaleSize.x / 2
    target_pos.y = pos.y - scaleSize.y / 2

    local scale = wolf.DoScaleTo:Create(durtion, scale)
    local move = wolf.DoMoveTo:Create(durtion, _pos)

    local spawn = wolf.DoSpawn:Create(scale, move)
    target:RunAction(spawn)


end

function StoreDialogView:ShowBoughtAction( target )
    
    if not target then
        return
    end

    target:Show()
    local size = target:GetSize()
    local pos = target:GetLocalPos()
    local anchor_point = target:GetAnchorPoint()
    local label = wolf.UnitUIMgr:GetUINode(target, "label")
    if anchor_point.x ~= 0.5 then
        target:SetAnchorPoint(cc.p(0.5,0.5))
        target:SetLocalPos(cc.p(pos.x + size.x / 2,pos.y + size.y / 2))
        label:SetAnchorPoint(cc.p(0.5,0.5))
    end
    
    target:SetLocalScale(cc.p(1.8,1.8))
    local scale = wolf.DoScaleTo:Create(0.4, 1.0)
    -- local move = wolf.DoMoveTo:Create(durtion, _pos)

    -- local spawn = wolf.DoSpawn:Create(scale, move)
    target:RunAction(scale)

end

local tip_type = {charge = 1,refresh = 2,other = 3}

function StoreDialogView:ShowTipsByIdx( statue,cost,text )
    local btnStr = nil
    local tipStr = nil
    local title = "   " 

    if statue == tip_type.charge then
        local data = StoreMgr.GetCostInfo()

        if data.type == 12 then
            btnStr = wolf.TranslateMgr:GetInstance():GetText("san_slg_common_charge")
            tipStr =  Utils.GenerateHtmlStr({"san_slg_common_charge_tip", "new_common", 35})--
        else
            btnStr = "san_slg_common_ok"
            --"san_slg_common_charge_tip"
            tipStr = Utils.GenerateHtmlStr({string.format(wolf.TranslateMgr:GetInstance():GetText("store_buy_charge_tip"),data.name), "new_common", 35})
        end

    elseif statue == tip_type.refresh then
        btnStr = wolf.TranslateMgr:GetInstance():GetText("town_hall_info_13")
        tipStr = Common.DialogBox_Str(
                "store_refresh_tip", 
                Common.DialogBox_pic(12, cost))
        title =  wolf.TranslateMgr:GetInstance():GetText("store_refresh_title")
    elseif statue == tip_type.other then
        btnStr = wolf.TranslateMgr:GetInstance():GetText("town_hall_button_info_3")
        tipStr =  Utils.GenerateHtmlStr({text or "san_slg_common_charge_tip", "new_common", 35})--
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
        Common.Pack(title, tipStr, nil--[[txt2]], btnStr, StoreMgr.ConfirmCal))

end

function StoreDialogView:RefreshViewByDatas( datas,itemNum,refreshData )
    self.panel_content:Show()
    local box = wolf.UnitUIMgr:GetUINode(self.panel_content,"panel_item/box_item")
    box:SetItemNum(itemNum)
    box:RefreshItem()

    local data = datas[1]
    local costType = data.type
    local costNum = data.num

    local refreshTime = refreshData.refreshTime
    local canRefresh = refreshData.canRefresh

    local img_res_bg = wolf.UnitUIMgr:GetUINode(self.panel_content,"img_bottom_tips_bg/img_diamond_bg")
    if costType then
        img_res_bg:Show()
        local img_diamond = wolf.UnitUIMgr:GetUINode(img_res_bg,"img_diamond_box/img_diamond")
        UIicon.SetIcon(img_diamond, costType,data.pic)
        local label_cost = wolf.UnitUIMgr:GetUINode(img_res_bg,"label")
        label_cost:SetTextStr(tostring(costNum))
        local num = 5
        local richStr = Utils.GenerateHtmlStr(
                {"store_refresh_time_tip_1", "new_ts3", 24},
                {tostring(num), "new_ts3", 24},
                {"store_refresh_time_tip_2", "new_ts3", 24}
                )
        local rich_reset_tip = wolf.UnitUIMgr:GetUINode(self.panel_content,"img_bottom_tips_bg/rich_reset_tip")
        rich_reset_tip:SetTextStr(richStr)

        local type = StoreMgr.curStoreType
        -- local label_cost_tip = wolf.UnitUIMgr:GetUINode(self.panel_content,"img_bottom_tips_bg/label_tips")
        -- label_cost_tip:SetTextStr(string.format(wolf.TranslateMgr:GetInstance():GetText("store_tips_1"),wolf.TranslateMgr:GetInstance():GetText("store_type_name_"..type)))
        self:SetTimerUI(refreshTime)

        local btn_refresh = wolf.UnitUIMgr:GetUINode(self.panel_content,"img_bottom_tips_bg/btn_refresh")
        rich_reset_tip:Hide()
        -- if refreshTime then
        --     rich_reset_tip:Hide()
        -- else
        --     rich_reset_tip:Show()
        -- end

        if not canRefresh then
            btn_refresh:Hide()
        else
            btn_refresh:Show()
        end
    else
        img_res_bg:Hide()
    end

end

function StoreDialogView:ShowCurrencyByNum( data )     
    data = data[1]
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    local img_res_bg = wolf.UnitUIMgr:GetUINode(self.panel_content,"img_bottom_tips_bg/img_diamond_bg")
    local img_diamond = wolf.UnitUIMgr:GetUINode(img_res_bg,"img_diamond_box/img_diamond")
    local label_cost = wolf.UnitUIMgr:GetUINode(img_res_bg,"label")
    label_cost:SetTextStr(tostring(num))
    img_res_bg:Show()
    UIicon.SetIcon(img_diamond, data.type)
    --img_diamond
end

function StoreDialogView:HideCurrency( )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    local img_res_bg = wolf.UnitUIMgr:GetUINode(self.panel_content,"img_bottom_tips_bg/img_diamond_bg")
    img_res_bg:Hide()
end

function StoreDialogView:ShowRefreshEffects( )
    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    local box = wolf.UnitUIMgr:GetUINode(self.panel_content, "panel_item/box_item")

    local fade_out = wolf.DoFadeOut:Create(0)
    local fade_in = wolf.DoFadeIn:Create(1)
    local action = wolf.DoSequence:Create(fade_out,fade_in)
    box:RunAction(action)
end

function StoreDialogView:SetTimerUI( leftTime)

    local layout = wolf.UnitUIMgr:GetUINode(self.ui, "Layout_store")
    local ui_timer = wolf.UnitUIMgr:GetUINode(self.panel_content, "img_bottom_tips_bg/timer_refresh")
    if not leftTime then
        ui_timer:Hide()
        return
    end
    ui_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, nil)
    local totalMilsec = 2 * 24 * 3600 * 1000
    -- Utils.DebugLog("Store","SetTimerUI")
    -- Utils.DebugLog("Store",totalMilsec)
    -- Utils.DebugLog("Store",leftTime)
    ui_timer:Show()
    -- ui_timer:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
    ui_timer:SetProgressTime(totalMilsec/1000)
    ui_timer:SetMaxNum(totalMilsec)
    ui_timer:SetCurNum(leftTime, true)
    ui_timer:SetCurNum(0, false)
    ui_timer:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, StoreMgr.LoadViewInfo)
end

function StoreDialogView:GetQualityBoxImg(quality)
    if nil == quality or 0 == quality or 1 == quality then
        return "icon_daoju_120_white","common_buzhen_di1","common_buzhen_xian1"
    elseif 2 == quality then
        return "icon_daoju_120_green","common_buzhen_di2","common_buzhen_xian2"
    elseif 3 == quality then
        return "icon_daoju_120_blue","common_buzhen_di3","common_buzhen_xian3"
    elseif 4 == quality then
        return "icon_daoju_120_purple","common_buzhen_di4","common_buzhen_xian4"
    elseif 5 == quality then
        return "icon_daoju_120_orange","common_buzhen_di5","common_buzhen_xian5"
    elseif 6 == quality then
        return "icon_daoju_120_red","common_buzhen_di6","common_buzhen_xian6"
    else
        return "icon_daoju_120_white","common_buzhen_di1","common_buzhen_xian1"
    end
end

function StoreDialogView:GetNameBgByQuality( quality )
    if nil == quality or 0 == quality or 1 == quality then
        return "common_pinzhi_white"
    elseif 2 == quality then
        return "common_pinzhi_green"
    elseif 3 == quality then
        return "common_pinzhi_blue"
    elseif 4 == quality then
        return "common_pinzhi_purple"
    elseif 5 == quality then
        return "common_pinzhi_orange"
    elseif 6 == quality then
        return "common_pinzhi_red"
    else
        return "common_pinzhi_hui"
    end
end

function StoreDialogView:SetTips( tips )
    if not tips then
        return
    end

    local _content = ""
    for i=1,#tips do
        local tip = tips[i]
        local content = wolf.TranslateMgr:GetInstance():GetText(tip.content)
        -- if i ~= #tips then
        --     content = content
        -- end
        content = Utils.GenerateHtmlStr(
            {content, tip.temp, tip.size}
        )
        _content = _content..content
    end

    local label_cost_tip = wolf.UnitUIMgr:GetUINode(self.panel_content,"img_bottom_tips_bg/label_tips")
    label_cost_tip:SetTextStr(_content)
end

return StoreDialogView