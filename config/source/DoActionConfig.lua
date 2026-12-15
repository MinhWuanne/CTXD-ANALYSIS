
DoActionConfig = DoActionConfig or {}

local NODE  = cc.p(0, 0)
local FUNC  = "ui_func"
local NAME  = "ui_name"
local WAIT  = -1
local SYNC  = -2
local INIT  = -1
local POS   = cc.p
local COLOR = cc.c4b

DoActionConfig.example = 
{
    {"anime/root/p1", 0, 1},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 1} },

    {"anime/root/p2", WAIT, 1},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 1} },

    {"anime/root/p3", WAIT, 1},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 1} },

    {"anime/root/p4", WAIT, 1},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 1} },

    {"anime/root/img", WAIT, 9.5},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 1.5} },
    {1.5,   {"DoFadeOut", 1.5} },
    {3,     {"DoPlaceTo", NODE} },
    {3,     {"DoPlaceBy", POS(-300, 0)} },
    {3,     {"DoFadeIn", 1.5} },
    {3,     {"DoCallFunc", FUNC} },
    {4.5,   {"DoEaseBackIn", {"DoMoveBy", 2.5, POS(600, 0)}} },
    {7,     {"DoEaseBackOut", {"DoMoveTo", 2.5, NODE}} },
    {9.5,   {"DoCallFunc", FUNC} },
}

-------------------------------
-- ¶¯×÷Ä£°å
DoActionConfig.template = 
{
    {NAME, 0, 1},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 1} },

    {"anime/root/p2", WAIT, 1},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 1} },

    {NAME, WAIT, 1},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 1} },

    {"anime/root/p4", WAIT, 1},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 1} },
}

-------------------------------

DoActionConfig.UIDialogNew_title = 
{
    {"", 0, 0.2},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoScaleInTo", 3} },
    {0,     {"DoScaleTo", 0.2, 1} },
    {0.15,  {"DoCallFunc", FUNC} },
    {0.2,   {"DoCallFunc", FUNC} },
}

DoActionConfig.UIDialogNew_effect = 
{
    {"", 0, 0.1},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.1} },
}

DoActionConfig.UIDialogNew_btn = 
{
    {"", 0, 0.2},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.2} },
    {0.2,   {"DoCallFunc", FUNC} },
}

DoActionConfig.UIDialogNew_dialog = 
{
    {"", 0, 0.45},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {INIT,  {"DoScaleInTo", 1, 0} },
    {0,     {"DoFadeIn", 0.25} },
    {0,     {"DoScaleTo", 0.25, 1, 1.3} },
    {0.25,  {"DoScaleTo", 0.15, 1, 0.85} },
    {0.4,   {"DoCallFunc", FUNC} },
    {0.4,   {"DoScaleTo", 0.05, 1, 1} },
}

-- À¼Ï£²âÊÔ
DoActionConfig.lanxi = 
{
    {"", 0, 1},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 1} },
    {0,     {"DoFadeIn", 1} },
}

-- Õ½¶·´ó¼¼ÄÜ¶¯»­×ó
DoActionConfig.battleSkillAtt = 
{
    {"", 0, 1.4},
    {INIT,  {"DoShow"} },
    {INIT,  {"DoPlaceTo", POS(-700, 700)} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.1} },
    {0,     {"DoMoveTo", 0.1, POS(10, -10)} },
    {0.1,   {"DoMoveTo", 0.05, NODE} },
    {0.9,   {"DoFadeOut", 0.2} },
    {0.9,   {"DoCallFunc", FUNC} },
    {1,   {"DoHide"} },

    {"Label_skill_name", 0.1, 0.32},
    {INIT,  {"DoHide"} },
    {INIT,  {"DoScaleInTo", 3} },
    {INIT,  {"DoAlpha", 255} },
    {0,     {"DoShow"} },
    {0,     {"DoScaleTo", 0.12, 1} },
    {0.15,  {"DoCallFunc", FUNC} }
}

-- Õ½¶·´ó¼¼ÄÜ¶¯»­ÓÒ
DoActionConfig.battleSkillDef = 
{
    {"", 0, 1.4},
    {INIT,  {"DoShow"} },
    {INIT,  {"DoPlaceTo", POS(700, 700)} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.1} },
    {0,     {"DoMoveTo", 0.1, POS(-10, -10)} },
    {0.1,   {"DoMoveTo", 0.05, NODE} },
    {0.9,   {"DoFadeOut", 0.2} },
    {0.9,   {"DoCallFunc", FUNC} },
    {1,   {"DoHide"} },
    
    {"Label_skill_name", 0.1, 0.32},
    {INIT,  {"DoHide"} },
    {INIT,  {"DoScaleInTo", 3} },
    {INIT,  {"DoAlpha", 255} },
    {0,     {"DoShow"} },
    {0,     {"DoScaleTo", 0.12, 1} },
    {0.15,  {"DoCallFunc", FUNC} }
}

DoActionConfig.battleHuFengHuanYu = 
{
    {"", 0, 2.1},
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.1} },
    {1.9,   {"DoFadeOut", 0.2} },
    {2.1,   {"DoHide"} },
    {2.1,   {"DoCallFunc", FUNC} },

    {"light", 0, 1.3},
    {INIT,  {"DoHide"} },
    {1.3,   {"DoShow"} },
    {1.3,   {"DoCallFunc", FUNC} },

    {"matte", 0, 0},
    {1.5,   {"DoHide"} },
}

-------------------------------
-- ºúºËÄÏ

-- ºúºËÄÏ²âÊÔ
DoActionConfig.huhenan = 
{
    {"ui", 0, 1},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 1} },
}

DoActionConfig.cultivateSoliderUplv = 
{
    {"", 0, 1},
    {INIT, {"DoHide"}},
    {INIT, {"DoAlpha", 255} },
    {INIT, {"DoPlaceTo", NODE}},
    {0,    {"DoShow"}},
    {0,    {"DoMoveBy", 0.5, POS(0, 20)}},
    {0.3,    {"DoMoveBy", 1, POS(0, 20)}},
    {1,    {"DoMoveBy", 0.7, POS(0, 40)}},
    {1.3,    {"DoFadeOut", 0.7}},
}

DoActionConfig.cultivateAttrShark = 
{
    {"label_force", 0, 1},
    {INIT, {"DoPlaceTo", NODE}},
    {0,    {"DoMoveBy", 0.15, POS(0, 10)}},
    {0.15, {"DoMoveBy", 0.3, POS(0, -10)}},
    {0.3,  {"DoMoveBy", 0.15, POS(0, 10)}},
    {0.45, {"DoMoveBy", 0.3, POS(0, -10)}},
   

    {"label_att", 0, 1},
    {INIT, {"DoPlaceTo", NODE}},
    {0,    {"DoMoveBy", 0.15, POS(0, 10)}},
    {0.15, {"DoMoveBy", 0.3, POS(0, -10)}},
    {0.3, {"DoMoveBy", 0.15, POS(0, 10)}},
    {0.45, {"DoMoveBy", 0.3, POS(0, -10)}},

    {"label_def", 0, 1},
    {INIT, {"DoPlaceTo", NODE}},
    {0,    {"DoMoveBy", 0.15, POS(0, 10)}},
    {0.15, {"DoMoveBy", 0.3, POS(0, -10)}},
    {0.3, {"DoMoveBy", 0.15, POS(0, 10)}},
    {0.45, {"DoMoveBy", 0.3, POS(0, -10)}},

    {"label_hp", 0, 1},
    {INIT, {"DoPlaceTo", NODE}},
    {0,    {"DoMoveBy", 0.15, POS(0, 10)}},
    {0.15, {"DoMoveBy", 0.3, POS(0, -10)}},
    {0.3,  {"DoMoveBy", 0.15, POS(0, 10)}},
    {0.45, {"DoMoveBy", 0.3, POS(0, -10)}},
    {0.9,  {"DoCallFunc", FUNC}}
}

-- 武将升品
DoActionConfig.soldierUpgradeQuality = 
{
    {"panel_name_b", 0.6, 0.3},             -- 升品前名字
    {INIT, {"DoAlpha", 0}},                 -- 设置透明度
    {INIT, {"DoPlaceBy", POS(-50, 0)}},     -- 设置初始位置    
    {0,    {"DoFadeIn", 0.2}},              -- 渐变
    {0,    {"DoMoveBy", 0.2, POS(80, 0)}},  -- 移动
    {0.1,  {"DoCallFunc", FUNC}},           -- 回调播放特效
    {0.2,  {"DoMoveBy", 0.1, POS(-30, 0)}}, -- 移动回弹

    {"img_arrow", 0.7, 0.3},                -- 箭头
    {INIT, {"DoAlpha", 0}},
    {INIT, {"DoPlaceBy", POS(-20, 0)}},
    {0,    {"DoFadeIn", 0.2}},
    {0,    {"DoMoveBy", 0.2, POS(30, 0)}},
    {0.2,  {"DoMoveBy", 0.1, POS(-10, 0)}},

    {"panel_name_a", 0.9, 0.3},             -- 升品后名字
    {INIT, {"DoAlpha", 0}},
    {INIT, {"DoPlaceBy", POS(-50, 0)}},
    {0,    {"DoFadeIn", 0.2}},
    {0,    {"DoMoveBy", 0.2, POS(80, 0)}},
    {0.2,  {"DoMoveBy", 0.1, POS(-30, 0)}},
    {0.3,  {"DoCallFunc", FUNC}},

    {"panel_fg", 0.6, 0.3},                 -- 分割线
    {INIT, {"DoPlaceBy", POS(550, 0)}},
    {0,    {"DoMoveBy", 0.3, POS(-550, 0)}},

    {"panel_reward/lbl_unlock", 0.9, 0.15}, -- 解锁天赋文字
    {INIT, {"DoAlpha", 0}},
    {INIT, {"DoPlaceBy", POS(-10, 0)}},
    {0,    {"DoFadeIn", 0.1}},
    {0,    {"DoMoveBy", 0.1, POS(15, 0)}},
    {0.1,  {"DoMoveBy", 0.05, POS(-5, 0)}},

    {"panel_reward/lbl_gift", 1.1, 0.15},   -- 天赋名称
    {INIT, {"DoScaleInTo", 3}},             -- 初始缩放比例
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.1}},
    {0,    {"DoScaleTo", 0.1, 0.7}},        -- 缩放动作
    {0.1,  {"DoScaleTo", 0.05, 1}},         -- 缩放回弹
    {0.15, {"DoCallFunc", FUNC}},

    {"panel_reward/rich_reward", 1.2, 0.1}, -- 天赋介绍
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.1}},

    {"panel_fight_power/panel_hero_fp/icon", 1.3, 0.1}, -- 战力icon
    {INIT, {"DoHide"} },
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},

    {"panel_fight_power/panel_hero_fp/rich_fp", 1.3, 0.15}, -- 升品前战力
    {INIT, {"DoAlpha", 0}},
    {INIT, {"DoPlaceBy", POS(-10, 0)}},
    {0,    {"DoFadeIn", 0.1}},
    {0,    {"DoMoveBy", 0.1, POS(15, 0)}},
    {0.1,  {"DoMoveBy", 0.05, POS(-5, 0)}},

    {"panel_fight_power/img_arrow", 1.4, 0.1},  -- 战力箭头
    {INIT, {"DoAlpha", 0}},
    {INIT, {"DoPlaceBy", POS(-10, 0)}},
    {0,    {"DoFadeIn", 0.1}},
    {0,    {"DoMoveBy", 0.05, POS(15, 0)}},
    {0.05, {"DoMoveBy", 0.05, POS(-5, 0)}},

    {"panel_fight_power/lbl_fp_a", 1.55, 0.1},  -- 升品后战力
    {INIT, {"DoAlpha", 0}},
    {INIT, {"DoPlaceBy", POS(-10, 0)}},
    {0,    {"DoFadeIn", 0.1}},
    {0,    {"DoMoveBy", 0.05, POS(15, 0)}},
    {0.05, {"DoMoveBy", 0.05, POS(-5, 0)}},
    {0.1,  {"DoCallFunc", FUNC}},

    {"panle_pre", 1.55, 0.1},               -- 升品前属性
    {INIT, {"DoAlpha", 0} },
    {INIT, {"DoPlaceBy", POS(-20, 0)}},
    {0,    {"DoFadeIn", 0.1}},
    {0,    {"DoMoveBy", 0.07, POS(30, 0)}},
    {0.05, {"DoMoveBy", 0.03, POS(-10, 0)}},

    {"panel_arrow", 1.6, 0.1},              -- 属性箭头
    {INIT, {"DoAlpha", 0} },
    {INIT, {"DoPlaceBy", POS(-20, 0)}},
    {0,    {"DoFadeIn", 0.1}},
    {0,    {"DoMoveBy", 0.07, POS(30, 0)}},
    {0.05, {"DoMoveBy", 0.03, POS(-10, 0)}},

    {"panle_aft", 1.65, 0.1},               -- 升品后箭头
    {INIT, {"DoAlpha", 0} },
    {INIT, {"DoPlaceBy", POS(-20, 0)}},
    {0,    {"DoFadeIn", 0.1}},
    {0,    {"DoMoveBy", 0.07, POS(30, 0)}},
    {0.05, {"DoMoveBy", 0.03, POS(-10, 0)}},
    {0.08, {"DoCallFunc", FUNC}},
}

-- 武将升星
DoActionConfig.soldierUpgradeStar = 
{
    {"Image_text", 0, 0.5},
    {INIT, {"DoScaleInTo", 2} },
    {0,     {"DoEaseBackOut", {"DoScaleTo", 0.4, 1}} },

    {"Panel_hero_pic_before", 0, 0.5},
    {INIT, {"DoAlpha", 0} },
    {0.4,    {"DoFadeIn", 0.5}},

    {"Panel_hero_pic_after", 0, 1.4},
    {INIT, {"DoAlpha", 0} },
    {INIT, {"DoPlaceBy", POS(-333, 0)} },
    {0.9,  {"DoFadeIn", 0.5}},
    {0.9,  {"DoMoveBy", 0.5, POS(333, 0)}},

    {"Image_arrow", 0, 1.4},
    {INIT, {"DoAlpha", 0} },
    {0.9,  {"DoFadeIn", 0.5}},

    {"Panel_fight_power", 0, 1.7},
    {INIT, {"DoAlpha", 0} },
    {1.2,  {"DoFadeIn", 0.5}},

    {"con_skill", 0, 1.7},
    {INIT, {"DoAlpha", 0} },
    {1.2,  {"DoFadeIn", 0.5}},

    {"Btn_ok", 0, 2.2},
    {INIT, {"DoAlpha", 0}},
    {1.7,  {"DoFadeIn", 0.5}},
}

-- 宝物升星
DoActionConfig.TreasureUpStar = 
{
    {"con_success_type/panel_up_star/cur_item", 0, 0.5},
    {INIT,   {"DoAlpha", 0} },
    {0.4,    {"DoFadeIn", 0.5}},

    {"con_success_type/panel_treasure_upstar/next_item", 0, 1.4},
    {INIT, {"DoAlpha", 0} },
    {INIT, {"DoPlaceBy", POS(-362, 0)} },
    {0.9,  {"DoFadeIn", 0.5}},
    {0.9,  {"DoMoveBy", 0.5, POS(362, 0)}},

    {"con_success_type/panel_treasure_upstar/strength_info", 0, 0.5},
    {INIT, {"DoAlpha", 0} },
    {1.2,  {"DoFadeIn", 0.5}},

    {"ui_btn_ly", 0, 0.5},
    {INIT, {"DoAlpha", 0}},
    {1.7,  {"DoFadeIn", 0.5}},
}

-- 装备合成、宝物精炼成功
DoActionConfig.EquipmentSuccess =
{
    {"", 0, 0},
    {INIT,   {"DoHide"}},
    {0,      {"DoShow"}},

    {"panel_success/equip_icon", 0, 0},
    {INIT,   {"DoHide"}},

    {"panel_success/lbl_lv", 0, 0},
    {INIT,   {"DoAlpha", 0}},
    {INIT,   {"DoPlaceBy", POS(0, -80)}},

    {"panel_success/lbl_open", 0, 0},
    {INIT,   {"DoAlpha", 0}},
    
    {"panel_success/lbl_awake", 0, 0},
    {INIT,   {"DoAlpha", 0}},

    {"panel_success/img_fengge", 0, 0},
    {INIT,   {"DoAlpha", 0}},

    {"panel_success/panel_attrs/panel_attr1/panel_attr", 0, 0},
    {INIT,   {"DoAlpha", 0} },

    {"panel_success/panel_attrs/panel_attr1/lbl_val", 0, 0},
    {INIT,   {"DoAlpha", 0} },

    {"panel_success/panel_attrs/panel_attr2/panel_attr", 0, 0},
    {INIT,   {"DoAlpha", 0} },

    {"panel_success/panel_attrs/panel_attr2/lbl_val", 0, 0},
    {INIT,   {"DoAlpha", 0} },

    {"panel_success/panel_attrs/panel_attr1/img_jt", 0, 0},
    {INIT, {"DoAlpha", 0} },
    {INIT, {"DoPlaceBy", POS(-362, 0)} },

    {"panel_success/panel_attrs/panel_attr2/img_jt", 0, 0},
    {INIT, {"DoAlpha", 0} },
    {INIT, {"DoPlaceBy", POS(-362, 0)} },

    {"panel_success/panel_attrs/panel_attr1/panel_attr_a", 0, 0},
    {INIT, {"DoAlpha", 0} },
    {INIT, {"DoPlaceBy", POS(-362, 0)} },

    {"panel_success/panel_attrs/panel_attr2/panel_attr_a", 0, 0},
    {INIT, {"DoAlpha", 0} },
    {INIT, {"DoPlaceBy", POS(-362, 0)} },

    {"panel_success/panel_attrs/panel_attr1/lbl_val_a", 0, 0},
    {INIT, {"DoAlpha", 0} },
    {INIT, {"DoPlaceBy", POS(-362, 0)} },

    {"panel_success/panel_attrs/panel_attr2/lbl_val_a", 0, 0},
    {INIT, {"DoAlpha", 0} },
    {INIT, {"DoPlaceBy", POS(-362, 0)} },
}

-- 装备合成、宝物精炼成功icon
DoActionConfig.EquipmentSuccessIcon =
{
    {"panel_success/equip_icon", 0, 0},
    -- {INIT,   {"DoHide"}},
    {0.5,    {"DoShow"}},
    {0.4,    {"DoCallFunc", FUNC}},
}

-- 装备合成、宝物精炼成功文字渐出上移
DoActionConfig.EquipmentSuccessLv =
{
    {"", 0, 0},
    {0.8,    {"DoFadeIn", 0.2}},
    {0.8,    {"DoMoveBy", 0.2, POS(0, 80)}},
}

-- 装备合成、宝物精炼成功文字渐出上移
DoActionConfig.EquipmentSuccessOpen =
{
    {"", 0, 0},
    {INIT,   {"DoPlaceBy", POS(0, -80)}},
    {1,      {"DoFadeIn", 0.2}},
    {1,      {"DoMoveBy", 0.2, POS(0, 80)}},
    {1.2,    {"DoCallFunc", FUNC}},
}

-- 装备合成、宝物精炼成功分割线
DoActionConfig.EquipmentSuccessFg =
{
    {"", 0, 0},
    -- {INIT,   {"DoAlpha", 0}},
    {0.8,    {"DoFadeIn", 0.2}},
    {1.0,    {"DoCallFunc", FUNC}},
}

-- 装备合成、宝物精炼成功属性变化
DoActionConfig.EquipmentSuccessAttr = 
{
    {"panel_success/panel_attrs/panel_attr1/panel_attr", 0, 0},
    {0.4,    {"DoFadeIn", 0.2}},

    {"panel_success/panel_attrs/panel_attr1/lbl_val", 0, 0},
    {0.4,    {"DoFadeIn", 0.2}},

    {"panel_success/panel_attrs/panel_attr2/panel_attr", 0, 0},
    {0.4,    {"DoFadeIn", 0.2}},

    {"panel_success/panel_attrs/panel_attr2/lbl_val", 0, 0},
    {0.4,    {"DoFadeIn", 0.2}},

    {"panel_success/panel_attrs/panel_attr1/img_jt", 0, 0},
    {0.6,  {"DoFadeIn", 0.4}},
    {0.6,  {"DoMoveBy", 0.4, POS(362, 0)}},

    {"panel_success/panel_attrs/panel_attr2/img_jt", 0, 0},
    {0.6,  {"DoFadeIn", 0.4}},
    {0.6,  {"DoMoveBy", 0.4, POS(362, 0)}},

    {"panel_success/panel_attrs/panel_attr1/panel_attr_a", 0, 0},
    {0.6,  {"DoFadeIn", 0.4}},
    {0.6,  {"DoMoveBy", 0.4, POS(362, 0)}},

    {"panel_success/panel_attrs/panel_attr2/panel_attr_a", 0, 0},
    {0.6,  {"DoFadeIn", 0.4}},
    {0.6,  {"DoMoveBy", 0.4, POS(362, 0)}},

    {"panel_success/panel_attrs/panel_attr1/lbl_val_a", 0, 0},
    {0.6,  {"DoFadeIn", 0.4}},
    {0.6,  {"DoMoveBy", 0.4, POS(362, 0)}},

    {"panel_success/panel_attrs/panel_attr2/lbl_val_a", 0, 0},
    {0.6,  {"DoFadeIn", 0.4}},
    {0.6,  {"DoMoveBy", 0.4, POS(362, 0)}},
    {1.0,  {"DoCallFunc", FUNC}},
}

-- 装备升星
DoActionConfig.EquipmentMerge = 
{
    {"dialogbox/up/title", 0, 0.5},
    {INIT,  {"DoScaleInTo", 2} },
    {0,     {"DoEaseBackOut", {"DoScaleTo", 0.4, 1}} },

    {"con_success_type/panel_equipment_merge/img_left_pic", 0, 0.5},
    {INIT,   {"DoAlpha", 0} },
    {0.4,    {"DoFadeIn", 0.5}},

    {"con_success_type/panel_equipment_merge/jiantou", 0, 1},
    {INIT, {"DoAlpha", 0} },
    {INIT, {"DoPlaceBy", POS(-362, 0)} },
    {0.9,  {"DoFadeIn", 0.5}},
    {0.9,  {"DoMoveBy", 0.5, POS(362, 0)}},

    {"con_success_type/panel_equipment_merge/img_right_pic", 0, 1.4},
    {INIT, {"DoAlpha", 0} },
    {INIT, {"DoPlaceBy", POS(-362, 0)} },
    {0.9,  {"DoFadeIn", 0.5}},
    {0.9,  {"DoMoveBy", 0.5, POS(362, 0)}},

    {"con_success_type/panel_equipment_merge/strength_info", 0, 0.5},
    {INIT, {"DoAlpha", 0} },
    {1.2,  {"DoFadeIn", 0.5}},

    {"ui_btn_ly", 0, 0.5},
    {INIT, {"DoAlpha", 0}},
    {1.7,  {"DoFadeIn", 0.5}},
}

DoActionConfig.StarScale = 
{
    {"", 0, 0},
    {INIT,  {"DoHide"}},
    {INIT,  {"DoScaleInTo", 2}},
    {0,     {"DoShow"} },
    {0,     {"DoEaseBackIn", {"DoScaleTo", 0.4, 1}}},
}

DoActionConfig.equipAttrShark = 
{
    {"", 0, 1},
    {INIT, {"DoPlaceTo", NODE}},
    {0,    {"DoMoveBy", 0.15, POS(0, 10)}},
    {0.15, {"DoMoveBy", 0.3, POS(0, -10)}},
    {0.3,  {"DoMoveBy", 0.15, POS(0, 10)}},
    {0.45, {"DoMoveBy", 0.3, POS(0, -10)}},
}

-- 副本新章节开启
DoActionConfig.secionStart =
{
    {"", 0, 1},
    {INIT, {"DoScaleInTo", 3}},
    {0,    {"DoShow"}},
    {0,    {"DoEaseBackIn", {"DoScaleTo", 0.6, 1}} },
    {1,    {"DoFadeOut", 0.4}},
    {1,    {"DoHide"}},
    {1.0,  {"DoCallFunc", FUNC}}
}

-- 宝物强化闪烁
DoActionConfig.tintAction =
{
    {"", 0, 1},
    {0 ,{
        "DoRepeatForever",
            {
                "DoSequence",
                    {"DoTintTo", 1, 122, 122, 122},
                    {"DoTintTo", 1, 255, 255, 255},
            }
        }
    }
}

-- 宝石强化闪烁
DoActionConfig.tintAction =
{
    {"", 0, 1},
    {0 ,{        
            "DoSequence",
            {"DoTintTo", 0.15, 122, 122, 122},
            {"DoTintTo", 0.15, 255, 255, 255},
            {"DoTintTo", 0.15, 122, 122, 122},
            {"DoTintTo", 0.15, 255, 255, 255},
        }
    }
}

-- 获得宝物
DoActionConfig.obtainDeco = 
{
    {"treasure", 0, 0},
    {INIT, {"DoHide"}},
    {0,    {"DoShow"}},
    
    {"attr/treasure_info/lbl_name", 0, 0},
    {INIT, {"DoScaleInBy", 3}},
    {0,    {"DoEaseBackOut", {"DoScaleTo", 0.12, 1}}},

    {"attr/treasure_info/page_attr/1/1", 0.3, 0},
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.1}},

    {"attr/treasure_info/page_attr/1/2", 0.4, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},
    {0.1,  {"DoCallFunc", FUNC}},

    {"attr/treasure_info/page_attr/2/1", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {"attr/treasure_info/page_attr/2/2", 0, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},    
    {INIT, {"DoHide"}},
    {"attr/treasure_info/page_attr/2/3", 0, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},    
    {INIT, {"DoHide"}},
    {"attr/treasure_info/page_attr/2/4", 0, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},    
    {INIT, {"DoHide"}},
    {"attr/treasure_info/page_attr/2/5", 0, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},    
    {INIT, {"DoHide"}},
    {"attr/treasure_info/page_attr/2/6", 0, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},    
    {INIT, {"DoHide"}},
    {"attr/treasure_info/page_attr/2/7", 0, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},    
    {INIT, {"DoHide"}},
    {"attr/treasure_info/page_attr/3/1", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {"attr/treasure_info/page_attr/3/2", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {"attr/treasure_info/page_attr/3/3", 0, 0},
    {INIT, {"DoAlpha", 0}},
}

-- 获得宝物
DoActionConfig.obtainTreasrue = 
{
    {"treasure", 0, 0},
    {INIT, {"DoHide"}},
    {0,    {"DoShow"}},
--
    -- {"treasure/img_treasure", 0.1, 0},
    -- {INIT, {"DoPlaceTo", NODE}},
    -- {INIT, {"DoPlaceBy", POS(0, 710)}},
    -- {0,    {"DoMoveBy", 0.1, POS(0, -710)}},
    -- {0.08, {"DoCallFunc", FUNC}},
    
    {"attr/treasure_info/lbl_name", 0, 0},
    {INIT, {"DoScaleInBy", 3}},
    {0,    {"DoEaseBackOut", {"DoScaleTo", 0.12, 1}}},

    {"attr/treasure_info/page_attr/1/1", 0.3, 0},
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.1}},

    {"attr/treasure_info/page_attr/1/2", 0.4, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},

    {"attr/treasure_info/page_attr/1/3", 0.5, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},
    {0.1,  {"DoCallFunc", FUNC}},

    {"attr/treasure_info/page_attr/2/1", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {"attr/treasure_info/page_attr/2/2", 0, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},    
    {INIT, {"DoHide"}},
    {"attr/treasure_info/page_attr/2/3", 0, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},    
    {INIT, {"DoHide"}},
    {"attr/treasure_info/page_attr/2/4", 0, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},    
    {INIT, {"DoHide"}},
    {"attr/treasure_info/page_attr/2/5", 0, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},    
    {INIT, {"DoHide"}},
    {"attr/treasure_info/page_attr/3/1", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {"attr/treasure_info/page_attr/3/2", 0, 0},
    {INIT, {"DoAlpha", 0}},
}

DoActionConfig.obtainTreasrue_random = 
{
    {"attr/treasure_info/page_attr/2/1", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.1}},

    {"attr/treasure_info/page_attr/2/2", 0.1, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},

    {"attr/treasure_info/page_attr/2/3", 0.2, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},

    {"attr/treasure_info/page_attr/2/4", 0.3, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},
    {0.1,  {"DoCallFunc", FUNC}},

    {"attr/treasure_info/page_attr/2/5", 0.4, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},
    {0.1,  {"DoCallFunc", FUNC}},
}

DoActionConfig.obtainTreasrue_random_one = 
{
    {"attr/treasure_info/page_attr/2/1", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.1}},

    {"attr/treasure_info/page_attr/2/2", 0.1, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},
    {0.1,  {"DoCallFunc", FUNC}},
}

DoActionConfig.obtainTreasrue_random_two = 
{    
    {"attr/treasure_info/page_attr/2/1", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.1}},

    {"attr/treasure_info/page_attr/2/2", 0.1, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},

    {"attr/treasure_info/page_attr/2/3", 0.2, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},
    {0.1,  {"DoCallFunc", FUNC}},
}

DoActionConfig.obtainTreasrue_random_three = 
{    
    {"attr/treasure_info/page_attr/2/1", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.1}},

    {"attr/treasure_info/page_attr/2/2", 0.1, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},

    {"attr/treasure_info/page_attr/2/3", 0.2, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},

    {"attr/treasure_info/page_attr/2/4", 0.3, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},
    {0.1,  {"DoCallFunc", FUNC}},
}

DoActionConfig.obtainTreasrue_random_six = 
{
    {"attr/treasure_info/page_attr/2/1", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.1}},

    {"attr/treasure_info/page_attr/2/2", 0.1, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},

    {"attr/treasure_info/page_attr/2/3", 0.2, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},

    {"attr/treasure_info/page_attr/2/4", 0.3, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},
    {0.1,  {"DoCallFunc", FUNC}},

    {"attr/treasure_info/page_attr/2/5", 0.4, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},
    {0.1,  {"DoCallFunc", FUNC}},

    {"attr/treasure_info/page_attr/2/6", 0.5, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},
    {0.1,  {"DoCallFunc", FUNC}},

    {"attr/treasure_info/page_attr/2/7", 0.6, 0},
    {INIT, {"DoPlaceTo", NODE}},
    {INIT, {"DoPlaceBy", POS(-300, 0)}},
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},
    {0,    {"DoMoveBy", 0.1, POS(300, 0)}},
    {0.1,  {"DoCallFunc", FUNC}},
}

DoActionConfig.obtainTreasrue_skill = 
{
    {"attr/treasure_info/page_attr/3/1", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.1}},

    {"attr/treasure_info/page_attr/3/2", 0.1, 0},
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.2}},
    {0.2,  {"DoCallFunc", FUNC}},
}


DoActionConfig.obtainDecoEff = 
{
    {"attr/treasure_info/page_attr/3/1", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.1}},

    {"attr/treasure_info/page_attr/3/2", 0.1, 0},
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.2}},

    {"attr/treasure_info/page_attr/3/3", 0.3, 0},
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.2}},
    {0.2,  {"DoCallFunc", FUNC}},
}

--宝物强化icon浮动
DoActionConfig.treasure_icon_move = 
{   
    {"", 0, 1},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoHide"}},
    {0,     {"DoShow"}},
    {0 ,{
        "DoRepeatForever",
            {
                "DoSequence",
                    {"DoMoveBy", 1, POS(0, 10)},
                    {"DoMoveBy", 1, POS(0, -10)},
            }
        }
    }
}

-- 宝物强化
DoActionConfig.treasure_strength = 
{
    {"", 0, 1},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoShow"}},
    {INIT,  {"DoScaleInBy", 1}},
    {0,     {"DoCallFunc", FUNC}},
    {0.3,   {"DoCallFunc", FUNC}},
    {0.4,   {"DoEaseBackIn", {"DoMoveTo", 0.7, POS(286, 89)}}},
    {0.5,   {"DoCallFunc", FUNC}},
    {1.1,   {"DoCallFunc", FUNC}},
}

-- 科技切换
DoActionConfig.switch_technology = 
{
    {"", 0, 4.4},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoShow"}},
    {0,     {"DoEaseBackOut", {"DoMoveBy", 2, POS(1006, 0)}}},
    {2,     {"DoCallFunc", FUNC}},
    {2.4,   {"DoCallFunc", FUNC}},
    {2.4,   {"DoEaseBackOut", {"DoMoveBy", 2, POS(-1006, 0)}}},
    {4.4,   {"DoCallFunc", FUNC}},
}

-- 科技切换齿轮移动动作
DoActionConfig.switch_technology_gear = 
{
    {"", 0, 4.4},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoShow"}},
    {0,     {"DoRotateBy", 2, 360}},
    {0,     {"DoEaseBackOut", {"DoMoveBy", 2, POS(1006, 0)}}},
    {2,     {"DoCallFunc", FUNC}},
    {2.4,   {"DoCallFunc", FUNC}},
    {2.4,   {"DoRotateBy", 2, -360}},
    {2.4,   {"DoEaseBackOut", {"DoMoveBy", 2, POS(-1006, 0)}}},
    {4.4,   {"DoCallFunc", FUNC}},
}

-- 科技切换齿轮旋转动作
DoActionConfig.switch_technology_gear_rotate = 
{
    {"", 0, 4.4},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoShow"}},
    {0,     {"DoRotateBy", 2, 360}},
    {2.4,   {"DoRotateBy", 2, -360}},
}


DoActionConfig.switch_technology_line = 
{
    {"", 0, 4.4},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoShow"}},
    {0,     {"DoMoveBy", 2, POS(560, 0)}},
    {2.4,   {"DoMoveBy", 2, POS(-560, 0)}},
}

DoActionConfig.switch_technology_line_reverse = 
{
    {"", 0, 4.4},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoShow"}},
    {0,     {"DoMoveBy", 2, POS(-560, 0)}},
    {2.4,   {"DoMoveBy", 2, POS(560, 0)}},
}

-- 强化大师达成
DoActionConfig.equipment_strength_achive = 
{
    {"panel_icons/img_icon_b", 0, 0},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoPlaceBy", POS(-200, 0)}},      -- 初始放置位置
    {INIT,  {"DoScaleInTo", 0}},               -- 初始缩放比例
    {0,     {"DoMoveBy", 0.3, POS(260, 0)}},   -- 移动距离
    {0,     {"DoScaleTo", 0.3, 1.2}},          -- 缩放动作
    {0.3,   {"DoMoveBy", 0.1, POS(-60, 0)}},   -- 移动回弹（第一个0.3表示0.3s开始执行该动作）
    {0.3,   {"DoScaleTo", 0.1, 1}},            -- 缩放回弹（0.1表示动作持续时间）

    {"panel_icons/lbl_lv_b", 0.3, 0},          -- 0.3  动作开始执行的延迟时间
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoPlaceBy", POS(-200, 0)}},
    {INIT,  {"DoHide"}},
    {0,     {"DoShow"}},
    {0,     {"DoMoveBy", 0.2, POS(230, 0)}},
    {0,     {"DoMoveBy", 0.1, POS(-30, 0)}},

    {"panel_icons/img_jt", 0.35, 0},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoPlaceBy", POS(-152, 0)}},
    {INIT,  {"DoHide"}},
    {0,     {"DoShow"}},
    {0,     {"DoMoveBy", 0.2, POS(172, 0)}},
    {0.1,   {"DoMoveBy", 0.1, POS(-20, 0)}},

    {"panel_icons/img_icon_a", 0.4, 0},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoPlaceBy", POS(-200, 0)}},
    {INIT,  {"DoScaleInTo", 0}},
    {0,     {"DoMoveBy", 0.3, POS(260, 0)}},
    {0,     {"DoScaleTo", 0.3, 1.2}},
    {0.3,   {"DoMoveBy", 0.1, POS(-60, 0)}},
    {0.3,   {"DoScaleTo", 0.1, 1}},

    {"panel_icons/lbl_lv_a", 0.7, 0},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoPlaceBy", POS(-200, 0)}},
    {INIT,  {"DoHide"}},
    {0,     {"DoShow"}},
    {0,     {"DoMoveBy", 0.2, POS(230, 0)}},
    {0,     {"DoMoveBy", 0.1, POS(-30, 0)}},

    {"panel_icons/img_fg1", 0.8, 0},
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.1}},

    {"panel_icons/img_fg2", 0.8, 0},
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.1}},

    {"panel_icons/lbl_con", 0.85, 0.1},
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.1} },

    {"panel_icons/lbl_condition", 0.85, 0.1},
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.1} },

    {"panel_attrs/panel_attr_name", 0.9, 0},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoPlaceBy", POS(-200, 0)}},
    {INIT,  {"DoHide"}},
    {0,     {"DoShow"}},
    {0,     {"DoMoveBy", 0.3, POS(260, 0)}},
    {0.3,   {"DoMoveBy", 0.1, POS(-60, 0)}},

    {"panel_attrs/panel_val_b", 1, 0},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoPlaceBy", POS(-200, 0)}},
    {INIT,  {"DoHide"}},
    {0,     {"DoShow"}},
    {0,     {"DoMoveBy", 0.3, POS(260, 0)}},
    {0.3,   {"DoMoveBy", 0.1, POS(-60, 0)}},

    {"panel_attrs/panel_dir", 1.1, 0},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoPlaceTo", POS(-200, 0)}},
    {INIT,  {"DoHide"}},
    {0,     {"DoShow"}},
    {0,     {"DoMoveBy", 0.3, POS(260, 0)}},
    {0.3,   {"DoMoveBy", 0.1, POS(-60, 0)}},

    {"panel_attrs/panel_val_a", 1.2, 0},
    {INIT,  {"DoPlaceTo", NODE}},
    {INIT,  {"DoPlaceTo", POS(-200, 0)}},
    {INIT,  {"DoHide"}},
    {0,     {"DoShow"}},
    {0,     {"DoMoveBy", 0.3, POS(260, 0)}},
    {0.3,   {"DoMoveBy", 0.1, POS(-60, 0)}},    

    {"panel_attrs/panel_val_add", 1.4, 0},
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.2} },

    {"panel_attrs/panel_up_dir", 1.6, 0},
    {INIT,  {"DoHide"}},
    {0,     {"DoShow"}},
}

DoActionConfig.BattleResult =
{
    {"", 0, 0},
    {INIT, {"DoHide"}},
    {0,    {"DoShow"}},

    {"panel_title/result_bg", 0, 0},
    {INIT,  {"DoPlaceBy", POS(-976, -976*math.tan(22))}},
    {0,     {"DoMoveBy", 0.1, POS(976, 976*math.tan(22))}},

    {"panel_title/d_bg", 0, 0},
    {INIT,  {"DoPlaceBy", POS(-906, -906*math.tan(22))}},
    {0,     {"DoMoveBy", 0.1, POS(906, 906*math.tan(22))}},
    {0.1,   {"DoCallFunc", FUNC}}, -- 成功、失敗時英雄動畫

    {"panel_title/panel_info/lbl_result", 1, 0},
    {INIT,  {"DoAlpha", 0}},
    {INIT,  {"DoScaleInTo", 0.2}},
    {INIT,  {"DoPlaceTo", POS(497, -378)}},
    {0,     {"DoFadeIn", 0.1}},
    {0.15,  {"DoCallFunc", FUNC}}, -- 结果文字背景特效
    {0,     {"DoScaleTo", 0.4, 3}},
    {0.4,   {"DoScaleTo", 0.1, 1}},
    {0.4,   {"DoRotateBy", 0.1, 10}},
    {0.8,   {"DoMoveBy", 0.2, POS(-497, 378)}},
    {0.8,   {"DoRotateBy", 0.2, -10}},
    {0.85,  {"DoCallFunc", FUNC}}, -- 经验条等动作
    {0.95,  {"DoCallFunc", FUNC}}, -- 右侧结算奖励、星级等评定

    {"img_shine", 0.9, 0},
    {INIT,  {"DoAlpha", 0}},
    {0,     {"DoFadeIn", 0.1}},
    {1,     {"DoFadeOut", 0.15}},
    {1.15,  {"DoHide"}},

    {"panel_title/panel_info/lbl_hp", 1, 0},
    {INIT,  {"DoHide"}},
    {0.85,  {"DoShow"}},

    {"panel_title/panel_info/bar_bg", 1, 0},
    {INIT,  {"DoHide"}},
    {0.85,  {"DoShow"}},
    
    {"panel_heros/bg1", 0.1, 0},
    {INIT,  {"DoPlaceBy", POS(-800, -800*math.tan(10.65))}},

    {"panel_heros/bg2", 0.4, 0},
    {INIT,  {"DoPlaceBy", POS(800, 800*math.tan(10.65))}},

    {"panel_heros/bg3", 0.7, 0},
    {INIT,  {"DoPlaceBy", POS(-800, -800*math.tan(10.65))}},

    {"panel_tech", 0, 0},
    {INIT, {"DoPlaceBy", POS(240, 0)}},
    {"panel_achive/lbl_reach", 0, 0},
    {INIT, {"DoHide"}},
    {"panel_achive/img_line", 0, 0},
    {INIT, {"DoHide"}},
    {"panel_achive/panel_star/1", 0, 0},
    {INIT, {"DoHide"}},
    {"panel_achive/panel_star/2", 0, 0},
    {INIT, {"DoHide"}},
    {"panel_achive/panel_star/3", 0, 0},
    {INIT, {"DoHide"}},
    {"panel_result/panel_reward/lbl_reward", 0, 0},
    {INIT, {"DoHide"}},
    {"panel_result/panel_reward/reward1", 0, 0},
    {INIT, {"DoHide"}},
    {"panel_result/panel_reward/reward2", 0, 0},
    {INIT, {"DoHide"}},
    {"panel_result/panel_reward/reward3", 0, 0},
    {INIT, {"DoHide"}},
    {"panel_result/panel_reward/reward4", 0, 0},
    {INIT, {"DoHide"}},
    {"panel_result/panel_reward/reward5", 0, 0},
    {INIT, {"DoHide"}},
    {"panel_achive/panel_lsyj", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {"panel_achive/panel_wduel", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {"panel_achive/panel_pt", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {"panel_achive/lbl_emperorCity", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {"panel_achive/panel_arena", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {"panel_result/power", 0, 0},
    {INIT, {"DoHide"}},
    {"img_line", 0, 0},
    {INIT, {"DoHide"}},
}

DoActionConfig.BattleResultWin =
{
    {"panel_heros/bg1", 0, 0},
    {0,     {"DoMoveBy", 0.3, POS(800, 800*math.tan(10.65))}},

    {"panel_heros/bg2", 0.25, 0},
    {0,     {"DoMoveBy", 0.3, POS(-800, -800*math.tan(10.65))}},

    {"panel_heros/bg3", 0.5, 0},
    {0,     {"DoMoveBy", 0.3, POS(800, 800*math.tan(10.65))}},

    {"img_shine", 1.45, 0},
    {0,     {"DoFadeOut", 0.3}},
}

DoActionConfig.BattleResultLose =
{
    {"panel_heros/bg1", 0, 0},
    {INIT,  {"DoPlaceBy", POS(800, 800*math.tan(10.65))}},
    {INIT,  {"DoAlpha", 0}},
    {0,     {"DoFadeIn", 0.3}},

    {"panel_heros/bg2", 0.3, 0},
    {INIT,  {"DoPlaceBy", POS(-800, -800*math.tan(10.65))}},
    {INIT,  {"DoAlpha", 0}},
    {0,     {"DoFadeIn", 0.3}},

    {"panel_heros/bg3", 0.6, 0},
    {INIT,  {"DoPlaceBy", POS(800, 800*math.tan(10.65))}},
    {INIT,  {"DoAlpha", 0}},
    {0,     {"DoFadeIn", 0.3}},
    {1.6,   {"DoCallFunc", FUNC}}, -- 我要变强按钮
}

DoActionConfig.BattleResultTech =
{
    {"", 0, 0},
    {0,    {"DoEaseBackOut", {"DoMoveBy", 0.2, POS(-240, 0)}}},
    {0.2,  {"DoCallFunc", FUNC}},  -- 显示解锁动画
}
-- 战斗达成提示
DoActionConfig.BattleResultLblFg =
{
    {"lbl_reach", 0, 0},
    {INIT, {"DoHide"}},
    {INIT, {"DoScaleInTo", 0.7}},
    {INIT, {"DoAlpha", 128}},
    {0,    {"DoShow"}},
    {0,    {"DoFadeIn", 0.1}},
    {0,    {"DoEaseBackOut", {"DoScaleTo", 0.2, 1}}},

    {"img_line", 0.2, 0},
    {INIT, {"DoHide"}},
    {0,    {"DoShow"}},
    {0.2,  {"DoCallFunc", FUNC}},  -- 显示结算结果回调
}

DoActionConfig.BattleResultStar =
{    
    {"1", 0.2, 0},
    {INIT, {"DoHide"}},
    {INIT, {"DoAlpha", 128}},    
    {INIT, {"DoPlaceTo", POS(0, 20)}},
    {0,    {"DoShow"}},
    {0,    {"DoFadeIn", 0.1}},
    {0.1,  {"DoMoveBy", 0.2, POS(0, -30)}},
    {0.3,  {"DoCallFunc", FUNC}},
    {0.3,  {"DoMoveBy", 0.1, POS(0, 15)}},
    {0.4,  {"DoMoveBy", 0.05, POS(0, -5)}},
    
    {"2", 0.55, 0},
    {INIT, {"DoHide"}},
    {INIT, {"DoAlpha", 128}},    
    {INIT, {"DoPlaceTo", POS(0, 20)}},
    {0,    {"DoShow"}},
    {0,    {"DoFadeIn", 0.1}},
    {0.1,  {"DoMoveBy", 0.2, POS(0, -30)}},
    {0.3,  {"DoCallFunc", FUNC}},
    {0.3,  {"DoMoveBy", 0.1, POS(0, 15)}},
    {0.4,  {"DoMoveBy", 0.05, POS(0, -5)}},
    
    {"3", 0.9, 0},
    {INIT, {"DoHide"}},
    {INIT, {"DoAlpha", 128}},    
    {INIT, {"DoPlaceTo", POS(0, 20)}},
    {0,    {"DoShow"}},
    {0,    {"DoFadeIn", 0.1}},
    {0.1,  {"DoMoveBy", 0.2, POS(0, -30)}},
    {0.3,  {"DoCallFunc", FUNC}},
    {0.3,  {"DoMoveBy", 0.1, POS(0, 15)}},
    {0.4,  {"DoMoveBy", 0.05, POS(0, -5)}},
}

DoActionConfig.BattleResultOther =
{
    {"", 0, 0},
    {INIT, {"DoAlpha", 128}},
    {0,    {"DoShow"}},
    {0,    {"DoFadeIn", 0.1}},
    {0.2,  {"DoCallFunc", FUNC}},  -- 显示分割线
}

DoActionConfig.BattleResultReward =
{
    {"lbl_reward", 0, 0},
    {INIT, {"DoHide"}},
    {INIT, {"DoScaleInTo", 0.7}},
    {INIT, {"DoAlpha", 128}},
    {0,    {"DoShow"}},
    {0,    {"DoFadeIn", 0.1}},
    {0,    {"DoEaseBackOut", {"DoScaleTo", 0.2, 1}}},
    {0.2,  {"DoCallFunc", FUNC}},  -- 显示分割线

    {"reward1", 0, 0},
    {INIT, {"DoHide"}},
    {"reward2", 0, 0},
    {INIT, {"DoHide"}},
    {"reward3", 0, 0},
    {INIT, {"DoHide"}},
    {"reward4", 0, 0},
    {INIT, {"DoHide"}},
    {"reward5", 0, 0},
    {INIT, {"DoHide"}},
}

DoActionConfig.Login_logo =
{
    -- logo
    {"Logo", 0, 0},
    {INIT,  {"DoHide"}},
    {INIT,  {"DoScaleInTo", 5}},
    {0,     {"DoShow"}},
    {0,     {"DoScaleTo", 0.2, 0.8}},
    {0.2,   {"DoScaleTo", 0.1, 1}},
    {0.1,   {"DoCallFunc", FUNC}},
    -- 按钮
    {"EnterGame", 0.5, 0},
    {INIT,  {"DoHide"}},
    {INIT,  {"DoAlpha", 0}},
    {0,     {"DoShow"}},
    {0,     {"DoFadeIn", 1}},
    -- 
    {"Select_area", 0.5, 0},
    {INIT,  {"DoHide"}},
    {INIT,  {"DoAlpha", 0}},
    {0,     {"DoShow"}},
    {0,     {"DoFadeIn", 1}},
    {1,     {"DoCallFunc", FUNC}},
}

-- 战斗准备
DoActionConfig.battle_prepare = 
{
    {"self_info", 0.1, 0.4},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoPlaceBy", POS(0, 150)} },
    {0,     {"DoEaseBackOut", {"DoMoveBy", 0.4, POS(0, -150)}}},
    {"vs_info", 0.1, 0.4},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoPlaceBy", POS(0, 150)} },
    {0,     {"DoEaseBackOut", {"DoMoveBy", 0.4, POS(0, -150)}}},
    {"btn_array", 0.1, 0.4},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoPlaceBy", POS(0, 150)} },
    {0,     {"DoEaseBackOut", {"DoMoveBy", 0.4, POS(0, -150)}}},
    {"img_btn_bg", 0.1, 0.4},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoPlaceBy", POS(0, 150)} },
    {0,     {"DoEaseBackOut", {"DoMoveBy", 0.4, POS(0, -150)}}},
    {"battle", 0.2, 0.4},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoPlaceBy", POS(0, -350)} },
    {0,     {"DoEaseBackOut", {"DoMoveBy", 0.4, POS(0, 350)}}},
}

-- 英雄特性
DoActionConfig.new_hero_texing = 
{
    {"", 0, 0},
    {INIT,  {"DoHide"}},
    {0,     {"DoShow"}},
    {0,     {"DoCallFunc", FUNC}},  -- 动画开始
    -- 黑底
    {"black", 0, 0},
    {INIT,  {"DoShow"}},
    {0.45,  {"DoHide"}},
    -- 武将1
    {"hero_1", 0.05, 0},
    {INIT,  {"DoPlaceBy", POS(-400, 0)}},
    {INIT,  {"DoAlpha", 0}},
    {0,     {"DoFadeIn", 0.15}},
    {0,     {"DoEaseOut", {"DoMoveBy", 0.65, POS(400, 0)}, 16}},
    -- 武将2 淡化、放大
    {"hero_2", 0.15, 0},
    {INIT,  {"DoHide"}},
    {INIT,  {"DoPlaceBy", POS(-400, 0)}},
    {0,     {"DoShow"}},
    {0,     {"DoScaleTo", 0.35, 1.5}},
    {0,     {"DoFadeOut", 0.35}},
    -- 左边品质背景
    {"panel_bg/img_bg1", 0.55, 0},
    {INIT,  {"DoAlpha", 0}},
    {0,     {"DoFadeIn", 0.3}},
    -- 左下背景
    {"panel_bg/img_bg2", 0.55, 0},
    {INIT,  {"DoAlpha", 0}},
    {0,     {"DoFadeIn", 0.3}},
    -- 右上背景
    {"panel_bg/img_bg3", 0.55, 0},
    {INIT,  {"DoAlpha", 0}},
    {0,     {"DoFadeIn", 0.3}},
    -- 武将名字
    {"hero_info/img_name", 0.65, 0},
    {INIT,  {"DoPlaceBy", POS(-500, 0)}},
    {0,     {"DoMoveBy", 0.1, POS(500, 0)}},
    {0.15,  {"DoCallFunc", FUNC}},  -- 名字放大
    -- 武将名字2
    {"hero_info/img_name2", 0.75, 0},
    {INIT,  {"DoHide"}},
    {0,     {"DoShow"}},
    {0,     {"DoScaleTo", 0.25, 3}},
    {0,     {"DoFadeOut", 0.25}},
    -- 武将定位标题
    {"hero_info/panel_location/panel_type", 0.8, 0},
    {INIT,  {"DoAlpha", 0}},
    {INIT,  {"DoPlaceBy", POS(0, 20)}},
    {0,     {"DoFadeIn", 0.15}},
    {0,     {"DoMoveBy", 0.15, POS(0, -20)}},
    -- 武将定位介绍
    {"hero_info/panel_location/lbl_intro", 0.85, 0},
    {INIT,  {"DoAlpha", 0}},
    {0,     {"DoFadeIn", 0.2}},
    -- 必杀技标题
    {"hero_info/lbl_kill", 0.9, 0},
    {INIT,  {"DoAlpha", 0}},
    {INIT,  {"DoPlaceBy", POS(0, 20)}},
    {0,     {"DoFadeIn", 0.15}},
    {0,     {"DoMoveBy", 0.15, POS(0, -20)}},
    -- 必杀技介绍
    {"hero_info/panel_skill", 0.95, 0},
    {INIT,  {"DoAlpha", 0}},
    {0,     {"DoFadeIn", 0.2}},
    -- 碎片
    {"hero_info/lbl_chip", 1.0, 0},
    {INIT,  {"DoHide", 0}},
    {0,     {"DoShow", 0.15}},
    -- 关闭按钮
    {"btn_click", 0.9, 0},
    {INIT,  {"DoHide"}},
    {0,     {"DoShow"}},
    {0,     {"DoCallFunc", FUNC}},  -- 动画结束
}

-- 英雄觉醒太极旋转
DoActionConfig.hero_awake_taiji = 
{
    {"", 0, 0},
    {INIT,  {"DoRotateInTo", 120}},
    {INIT,  {"DoHide"}},
    {0,     {"DoShow"}},
    {0,     {"DoRotateBy", 0.5, -120}},
    {0.5,   {"DoEaseExponentialIn", {"DoRotateBy", 2, -1800}}},
    {2.5,   {"DoRotateBy", 0.5, 120}},
    {3.0,   {"DoRotateInTo", -120}},
    {3.0,   {"DoHide"}},
    {"left_taiji", 0, 0},
    {INIT,  {"DoPlaceBy", POS(-92, 0)}},
    {0,     {"DoMoveBy", 0.5, POS(92, 0)}},
    {2.5,   {"DoMoveBy", 0.5, POS(-92, 0)}},
    {3.0,   {"DoPlaceBy", POS(92, 0)}},
    {"right_taiji", 0, 0},
    {INIT,  {"DoPlaceBy", POS(92, 0)}},
    {0,     {"DoMoveBy", 0.5, POS(-92, 0)}},
    {2.5,   {"DoMoveBy", 0.5, POS(92, 0)}},
    {3.0,   {"DoPlaceBy", POS(-92, 0)}},
    {2.5,   {"DoCallFunc", FUNC}},
    {3.0,   {"DoCallFunc", FUNC}},
    {4.0,   {"DoCallFunc", FUNC}}
}

-- 英雄觉醒
DoActionConfig.hero_awake = 
{
    {"panel_skills/pre_skill", 0, 0},
    {INIT, {"DoAlpha", 0} },
    {INIT, {"DoHide"} },
    {INIT, {"DoPlaceBy", POS(-362, 0)} },
    {0,    {"DoShow"}},
    {0,    {"DoFadeIn", 0.5}},
    {0,    {"DoMoveBy", 0.5, POS(362, 0)}},

    {"img_arrow", 0.2, 0},
    {INIT, {"DoAlpha", 0}},
    {0,    {"DoFadeIn", 0.5}},

    {"panel_skills/aft_skill", 0.4, 0},
    {INIT, {"DoPlaceBy", POS(-362, 0)} },
    {INIT, {"DoHide"}},
    {0,    {"DoShow"}},
    {0,    {"DoFadeIn", 0.5}},
    {0,    {"DoMoveBy", 0.5, POS(362, 0)}},

    {"panel_reward", 0.9, 0},
    {INIT, {"DoAlpha", 0}},
    {INIT, {"DoHide"}},
    {0,    {"DoShow"}},
    {0,    {"DoFadeIn", 0.5}},

    {"panel_fight_power/panel_hero_fp/icon", 1.2}, -- 战力icon
    {INIT, {"DoHide"} },
    {0,    {"DoShow"}},
    {0,    {"DoCallFunc", FUNC}},

    {"panel_fight_power/panel_hero_fp/rich_fp", 1.2}, -- 升品前战力
    {INIT, {"DoAlpha", 0}},
    {INIT, {"DoPlaceBy", POS(-10, 0)}},
    {0,    {"DoFadeIn", 0.1}},
    {0,    {"DoMoveBy", 0.1, POS(15, 0)}},
    {0.1,  {"DoMoveBy", 0.05, POS(-5, 0)}},

    {"panel_fight_power/img_arrow", 1.4, 0.1},  -- 战力箭头
    {INIT, {"DoAlpha", 0}},
    {INIT, {"DoPlaceBy", POS(-10, 0)}},
    {0,    {"DoFadeIn", 0.1}},
    {0,    {"DoMoveBy", 0.05, POS(15, 0)}},
    {0.05, {"DoMoveBy", 0.05, POS(-5, 0)}},

    {"panel_fight_power/lbl_fp_a", 1.55, 0.1},  -- 升品后战力
    {INIT, {"DoAlpha", 0}},
    {INIT, {"DoPlaceBy", POS(-10, 0)}},
    {0,    {"DoFadeIn", 0.1}},
    {0,    {"DoMoveBy", 0.05, POS(15, 0)}},
    {0.05, {"DoMoveBy", 0.05, POS(-5, 0)}},
    {0.1,  {"DoCallFunc", FUNC}},
}

DoActionConfig.hero_gua_item =
{
    {"", 0, 0},
    {INIT, {"DoAlpha", 0}},
    {INIT, {"DoShow"}},
    {0,    {"DoFadeIn", 0.5}},
}
-------------------------------
-- ¸ß»Í

-- gaohuang
DoActionConfig.gaohuang = 
{
    {"ui", 0, 1},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 1} },
}

--皇城vs
DoActionConfig.emperorCityVs = 
{
    {"Image_info_self/panel_self", 0, 0.4},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoPlaceBy", POS(-350, 0)} },
    {0,     {"DoEaseBackOut", {"DoMoveBy", 0.4, POS(600, 0)}} },

    {"Image_info_rival/panel_rival", 0, 0.4},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoPlaceBy", POS(350, 0)} },
    {0,     {"DoEaseBackOut", {"DoMoveBy", 0.4, POS(-600, 0)}} },

    {"img_v", 0, 0.4},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoPlaceBy", POS(-650, 650)} },
    {INIT,  {"DoScaleInTo", 3 } }, 
    {0,     {"DoEaseBackOut", {"DoMoveBy", 0.4, POS(650, -650)}} },
    {0,     {"DoScaleTo", 0.3, 1}  },

    {"img_s", 0, 0.4},
    {INIT,  {"DoPlaceTo", NODE} },
    {INIT,  {"DoPlaceBy", POS(650, -650)} },
    {INIT,  {"DoScaleInTo", 3 } },
    {0,     {"DoEaseBackOut", {"DoMoveBy", 0.4, POS(-650, 650)}} },
    {0,     {"DoScaleTo", 0.3, 1}  },
    {0.25,   {"DoCallFunc", FUNC} },
    
    {"Image_vs", 0, 1},
    {1,   {"DoCallFunc", FUNC} },
}

--三国争霸
DoActionConfig.kindomBattlePanelHide = 
{
    {"", 0, 0.4},
    {INIT,  {"DoPlaceTo", NODE} },
    {0,     {"DoMoveBy", 0.4, POS(-415, 0)} },
    {0.4,   {"DoCallFunc", FUNC} },
}

DoActionConfig.kindomBattlePanelShow = 
{
    {"", 0, 0.4},
    {INIT,  {"DoPlaceTo", POS(-415, 0)} },
    {0,     {"DoMoveBy", 0.4, POS(415, 0)} },
    {0.4,   {"DoCallFunc", FUNC} },
}

DoActionConfig.TeamUpgrade =
{
    {"upgrade_item/upgrade_item_1", 0, 0},
    {INIT,  {"DoAlpha", 0} },

    {"upgrade_item/upgrade_item_2", 0, 0},
    {INIT,  {"DoAlpha", 0} },

    {"upgrade_item/upgrade_item_3", 0, 0},
    {INIT,  {"DoAlpha", 0} },

    -- 等级数字
    {"lbl_lv", 0, 0},
    {INIT,  {"DoScaleInTo", 0}},
    {0.1,   {"DoScaleTo", 0.05, 1.5}},
    {0.15,   {"DoScaleTo", 0.1, 1}},

    -- 火焰(右)
    {"img_huo_r", 0, 0},
    {INIT,  {"DoHide"}},
    {0.3,   {"DoShow"}},

    -- 火焰(左)
    {"img_huo_l", 0, 0},
    {INIT,  {"DoHide"}},
    {0.3,   {"DoShow"}},

    -- 红布
    {"img_hongbu", 0, 0},
    {INIT,  {"DoScaleInTo", 0}},
    {1.0,   {"DoScaleTo", 0.2, 0}},
    {1.2,   {"DoScaleTo", 0.1, 1.3}},
    {1.3,   {"DoScaleTo", 0.1, 1}},

    -- 等级文字
    {"lbl_upgrade", 0, 0},
    {INIT,  {"DoHide"}},
    {1.2,   {"DoShow"}},

    -- 光
    {"img_shine", 0, 0},
    {INIT,  {"DoHide"}},
    {1.2,   {"DoShow"}},

    -- 背景
    {"panel_bg", 0, 0},
    {INIT,  {"DoScaleInTo", 1, -0.2}},
    {INIT,  {"DoAlpha", 0}},
    {1.3,   {"DoFadeIn", 0.5}},
    {1.4,   {"DoScaleTo", 0.2, 1, 1.3}},
    {1.6,   {"DoScaleTo", 0.2, 1, 0.7}},
    {1.7,   {"DoScaleTo", 0.1, 1, 1}},

    -- 结束回调
    {1.5,   {"DoCallFunc", FUNC}},
}

--升级元素
DoActionConfig.UpgradeItemShow = 
{
    {"", 0, 0.4},
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoShow"} },
    {0,     {"DoFadeIn", 0.1} },
    {0.17,  {"DoCallFunc", FUNC} },
    {0.2,   {"DoCallFunc", FUNC} },
}

--升级 元素初始化
DoActionConfig.UpgradeInit = 
{
    {"level", 0, 0},
    {INIT, {"DoHide"} },

    {"tips", 0, 0},
    {INIT,  {"DoAlpha", 0} },
}

--升级 等级
DoActionConfig.UpgradeLevelShow = 
{
    {"", 0, 0},
    {INIT,  {"DoShow"} },

    {"info", 0, 0.2},
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.2} },

    {"prev_lv", SYNC, 0.2},
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.2} },

    {"effect", WAIT, 0.2},
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.2} },

    {"effect/img", WAIT, 0.2},
    {INIT,  {"DoHide"} },

    {"effect/img", WAIT, 0},
    {INIT,  {"DoShow"} },

    {"cur_lv", SYNC, 0.2},
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.2} },

    {"img_up", WAIT, 0.2},
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.2} },

    {0.2,   {"DoCallFunc", FUNC} },
}

--升级 开启图标
DoActionConfig.UpgradeLabelTag = 
{
    {"icon/open_tag", 0, 0.4},
    {INIT,  {"DoShow"} },
    {INIT,  {"DoScaleInTo", 1} },
    {0,     {"DoScaleTo", 0.3, 2} },
    {0.3,   {"DoScaleTo", 0.1, 1} },
    {0.4,   {"DoCallFunc", FUNC} },
}

--
DoActionConfig.UpgradeLevel = 
{
    {"", 0, 0.4},
    {INIT,  {"DoShow"} },
    {INIT,  {"DoScaleInTo", 1} },
    {0,     {"DoScaleTo", 0.3, 2} },
    {0.3,   {"DoScaleTo", 0.1, 1} },
    {0.4,   {"DoCallFunc", FUNC} },
}

--升级 tips
DoActionConfig.UpgradeTip = 
{
    {"", 0, 0.2},
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.2} },
    {0.2,   {"DoCallFunc", FUNC} },
}

--新功能开启
DoActionConfig.FunctionNew = 
{
    {"", 0, 0.4},
    {INIT,  {"DoScaleInTo", 1} },
    {0,     {"DoScaleTo", 0.4, 0} },
    {0.4,   {"DoCallFunc", FUNC} },
}

--资源奖励特效
DoActionConfig.ResourceGet =
{
    {"", 0, 0.05},
    {INIT,  {"DoScaleInTo", 1} },
    {0,     {"DoScaleTo", 0.01, 2} },
    {0.01,  {"DoScaleTo", 0.04, 1} },
}

-------------------------------
-- xupeng

-- demo
DoActionConfig.xupeng = 
{
    {"img_equip", 0, 1},
    {0 ,{
        "DoRepeatForever",
            {
                "DoSequence",
                    {"DoMoveBy", 1.2, POS(198, 132)},
                    {"DoAlpha", 0},
                    {"DoMoveBy", 1.2, POS(0, 0)},
            }
        }
    }
}

--新手引导手指滑动
DoActionConfig.FingerDragAct = 
{   
    {"", 0, 1},
    {0 ,{
        "DoRepeatForever",
            {
                "DoSequence",
                    {"DoMoveBy", 1.5, POS(881, -260)},
                    {"DoMoveBy", 1.5, POS(-881, 260)},
            }
        }
    }
}

--剧情箭头渐变
DoActionConfig.ArrowGradient = 
{   
    {"", 0, 1},
    {0 ,{
        "DoRepeatForever",
            {
                "DoSequence",
                    {"DoMoveBy", 1, POS(10, 0)},
                    {"DoMoveBy", 1, POS(-10, 0)},
            }
        }
    }
}

--战役提示动作
DoActionConfig.WarTipDown = 
{   
    {"", 0, 1},
    {"", 0, {"DoMoveBy", 1, POS(0, -220)}},
    {1,   {"DoCallFunc", FUNC} }
}

DoActionConfig.WarTipUp = 
{   
    {"", 0, 1},
    {"", 0, {"DoMoveBy", 1, POS(0, 220)}},
    {1,   {"DoCallFunc", FUNC} }
}
-------------------------------
-- ×ÞµÏ

-- ×ÞµÏ²âÊÔ
-- 装备副本
DoActionConfig.zoudi = 
{   
    {"img_equip", 0, 1},
    {0 ,{
        "DoRepeatForever",
            {
                "DoSequence",
                    {"DoMoveBy", 1.2, POS(0, 10)},
                    {"DoMoveBy", 1.2, POS(0, -10)},
            }
        }
    }
}

-- 皇城官位提升
DoActionConfig.Emperorcity_LevelUp = 
{
    {"", 0, 4},
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.5} },
    {0.5,   {"DoCallFunc", FUNC} },
}

DoActionConfig.Emperorcity_LevelUpReward = 
{
    {"", 0, 4},
    {INIT,  {"DoShow"} },
    {INIT,  {"DoAlpha", 0} },
    {0,     {"DoFadeIn", 0.5} },
    {0.5,   {"DoCallFunc", FUNC} },
    {3.75,  {"DoFadeOut", 0.25} },
    {4,     {"DoCallFunc", FUNC} },
}

-------------------------------
