BuffEffectTable = BuffEffectTable or { }

BuffEffectTable.buff = { }

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.BLEEDING] =
{
    name = "buff_status_BLEEDING",
    hero =
    {
        upper =
        {
            {
                type = "action",
                file = "Data/Art/Action/battle/buff.action",
                res = "bleeding",
                height = 150,
                bind = true,
                toEnvi = false,
                keepUpdateTimer = true
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.YANXIQIGU] =
{
    name = "buff_attr_SP_INCREASE",
    icon = "icon_buff_huifunuqi",
    troop =
    {
        upper =
        {
            {
                type = "action",
                file = "Data/Art/Action/battle/effect_zhanche_nu1.action",
                res = "hurt1",
                height = BattleConfig.Troop.TROOP_HEIGHT,
                bind = true,
                toEnvi = false,
                keepUpdateTimer = true
            }
        }
    },
    lanternShow = {
        troop =
        {
            upper =
            {
                {
                    type = "action",
                    file = "Data/Art/Action/battle/effect_zhanche_nu1.action",
                    res = "hurt2",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = true,
                    toEnvi = true,
                    posInstead = true,
                    keepUpdateTimer = true
                }
            }
        },
        troopPos = {
            {x = -20, y = 0},
            {x = 35, y = 70},
            {x = -80, y = 100},
        },
    },
    lantern = {
        troop =
        {
            upper =
            {
                {
                    type = "action",
                    file = "Data/Art/Action/battle/effect_zhanche_nu1.action",
                    res = "hurt2a",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = true,
                    toEnvi = false,
                    keepUpdateTimer = true,
                    posInstead = true,
                }
            }
        },
        delay = 0.3,
        troopPos = {
            {x = -20, y = 0},
            {x = 35, y = 70},
            {x = -80, y = 100},
        },
    },
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.BURNING] =
{
    name = "buff_status_BURNING",
    troop =
    {
        upper =
        {
            {
                type = "action",
                file = "Data/Art/Action/battle/buff.action",
                res = "burning",
                bind = true,
                toEnvi = false,
                pos = { x = 0, y = - 20 },
                height = BattleConfig.Troop.TROOP_HEIGHT,
                keepUpdateTimer = true
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.POISONED] =
{
    name = "buff_status_POISONED",
    icon = "icon_debuff_dugu",
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.FIRE_POISONED] =
{
    name = "buff_status_FIRE_POISONED",
    icon = "icon_debuff_weishe",
    troop =
    {
        upper =
        {
            {
                type = "action",
                file = "Data/Art/Action/battle/buff.action",
                res = "firePoisoned",
                bind = true,
                toEnvi = false,
                pos = { x = 0, y = - 20 },
                color = cc.c4f(255,255,154,255),
                height = BattleConfig.Troop.TROOP_HEIGHT,
                keepUpdateTimer = true
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.CHAOS] =
{
    name = "buff_status_CHAOS",
    hero =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/chaos/hunluan.xml",
                res = "hunluan/hunluan",
                height = 150,
                bind = true,
                toEnvi = false,
                keepUpdateTimer = true
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SILENT] =
{
    name = "buff_status_SILENT",
    hero =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/slient/chenmo.xml",
                res = "chengmochengmo/chenmo",
                height = 150,
                bind = true,
                toEnvi = false,
                keepUpdateTimer = true
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.STUN] =
{
    name = "buff_status_STUN",
    hero =
    {
        upper =
        {
            {
                type = "action",
                file = "Data/Art/Action/battle/buff.action",
                res = "stun",
                height = 150,
                bind = true,
                toEnvi = false,
                keepUpdateTimer = true
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.ACCUMULATE] =
{
    name = "buff_status_ACCUMULATE",
    troop =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/XuShiDaiFa/xushidaifa.xml",
                res = "xunhuan-buff/xunhuanbuff",
                bind = true,
                toEnvi = false,
                height = BattleConfig.Troop.TROOP_HEIGHT,
                keepUpdateTimer = true
            }
        },
        lower =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/XuShiDaiFa/xushidaifa.xml",
                res = "export/shifa-quanquan/shifa-quanquan",
                bind = true,
                toEnvi = true,
                keepUpdateTimer = true
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.FROZEN] =
{
    name = "buff_status_FROZEN",
    troop =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/frozen/bingdong.xml",
                res = "export/bingdong/bingdong",
                bind = true,
                toEnvi = false,
                keepUpdateTimer = true
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.FROZEN_BREAK] =
{
    -- name = "buff_status_FROZEN",
    troop =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/GuXinMieHun/simayi02.xml",
                res = "bingshan/bingshan",
                bind = false,
                toEnvi = true,
                scale = 2.5,
                -- hideDuration = 3.0,
                sortLevel = 2,
            },
        },
    },
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.BLIZZAGA] =
{
    name = "buff_status_FROZEN",
    hero =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/GuXinMieHun/simayi02.xml",
                res = "buff/buff",
                bind = true,
                toEnvi = false,
                scale = 1.5,
                keepUpdateTimer = true,
                delay = 1.0,
            },
        }
    },
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.MARK] = { }

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.MARK][BattleConstants.BuffId.AO_XIAO_SI_FANG_ENEMY] =
{
    name = "buff_status_MARK",
    hero =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/mark_AoXiaoSiFang/xushujianfla.xml",
                res = "xushujian/xushujian",
                bind = true,
                toEnvi = true,
                height = 250,
                scale = 0.7,
                keepUpdateTimer = true
            }
        }
    },
    levels =
    {
        [1] = "xushujian/xushujian",
        [2] = "xushujian-zise/xushujian-zise",
        [3] = "xushujian-chengse/xushujian-chengse"
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.MARK][BattleConstants.BuffId.AO_XIAO_SI_FANG_ENEMY_AWAKE] = BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.MARK][BattleConstants.BuffId.AO_XIAO_SI_FANG_ENEMY]

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.MARK][BattleConstants.BuffId.FENG_CHI_DIAN_CHE_ENEMY] =
{
    hero =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/mark_FengChiDianChe/buff.xml",
                res = "export/BUFF/buff",
                bind = true,
                toEnvi =
                true,
                height = 150,
                scale = 0.7,
                keepUpdateTimer = true
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.MARK][BattleConstants.BuffId.FENG_CHI_DIAN_CHE_ENEMY_AWAKE] = BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.MARK][BattleConstants.BuffId.FENG_CHI_DIAN_CHE_ENEMY]

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SHOCKED] =
{
    name = "buff_status_SHOCKED",
    icon = "icon_debuff_weishe"
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.ROARED] =
{
    name = "buff_status_ROARED",
    icon = "icon_debuff_nuhou"
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.BLAZING_OIL] =
{
    name = "buff_status_BLAZING_OIL",
    icon = "icon_debuff_ranyou"
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SHIELDER] =
{
    name = "buff_status_SHIELDER",
    hero =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/shielder/hudun.xml",
                res = "export/dundaochu/hudun",
                bind = true,
                toEnvi = false,
                height = 500,
                keepUpdateTimer = true,
                operations =
                {
                    { type = "sound", file = "buff/shielder" },
                    { type = "moveHeight", height = 0, duration = 0.15 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.15 }
                }
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SHIELDER_FIRE] =
{
    name = "buff_status_SHIELDER_FIRE",
    shielder =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/buff/shielderFire/huodun.xml",
        res = "export/huodun/huodun",
        height = 80,
        scale = 0.7,
        keepUpdateTimer =
        true
    },
    shielderBreak =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/shielderFire/dunsui.xml",
                res = "export/dunsui/dunsui",
                height = 80,
                scale = 0.7,
                bind = true,
                toEnvi = true,
                events =
                {
                    { name = "ATT", delay = 0.15 }
                }
            }
        }
    },
    shielderBreakSplash =
    {
        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml",
                        res = "huo/huo",
                        height = BattleConfig.Troop.TROOP_HEIGHT,
                        bind = false,
                        toEnvi = true,
                        defFlipX = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                        }
                    }
                }
            }
        },
        hitDelay = { 0, 0.2 },
        hitSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,
        hitActDelaySinceEffect = 0.1,
        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SHIELDER_WATER] =
{
    name = "buff_status_SHIELDER_WATER",
    shielder =
    {
        type =
        "dragonBones",
        file = "Data/Art/DragonBones/battle/buff/shielderWater/shuidun.xml",
        res = "export/shuidun/shuidun",
        height = 80,
        scale = 0.7,
        keepUpdateTimer = true
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SHIELDER_EARTH] =
{
    name = "buff_status_SHIELDER_EARTH",
    shielder =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/buff/shielderEarth/fangyulijiacheng.xml",
        res = "fangyubuff/fangyulijiacheng",
        height = 80,
        scale = 0.8,
        keepUpdateTimer = true
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SHIELDER_METAL] =
{
    name = "buff_status_SHIELDER_METAL",
    shielderSingle =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/buff/shielderMetal/yuanshao_buff.xml",
        res = "export/buff_jian/buff_jian",
        scale = 0.6,
        height = 20,
        keepUpdateTimer = true,
        showDuration = 0.1,
        operations =
        {
            { type = "moveHeight", height = 80, duration = 0.4, ease = "DoEaseBackOut" }
        }
    },
    shielderSingleBreak =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/buff/shielderMetal/yuanshao_buff.xml",
        res = "export/buff_jiansui/buff_jiansui",
        scale = 0.6,
        height = 80,
    },
    rotateShieldSelf = false,
    rotateParams =
    {
        [1] = { num = 10, radius = 100, period = 3 },
        [2] = { num = 7, radius = 80, period = 2.7 },
        [3] = { num = 4, radius = 60, period = 2.4 },
        [4] = { num = 2, radius = 40, period = 2.1 },
        [5] = { num = 1, radius = 40, period = 1.5 }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SHIELDER_WHITE_TIGER] =
{
    name = "buff_status_SHIELDER_WHITE_TIGER",
    shielderSingle =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/HongHuangHaoJie/sunjian.xml",
        res = "export/dun/buff-dun",
        height = 80,
        keepUpdateTimer = true,
        showDuration = 0.1
    },
    shielderSingleBreak =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/HongHuangHaoJie/sunjian.xml",
        res = "export/buff/buff-dunsui",
        height = 80,
    },
    rotateShieldSelf = true,
    rotateParams =
    {
        [1] = { num = 6, radius = 90, period = 3 },
        [2] = { num = 4, radius = 75, period = 2.7 },
        [3] = { num = 3, radius = 60, period = 2.4 },
        [4] = { num = 2, radius = 50, period = 2.1 },
        [5] = { num = 1, radius = 40, period = 1.5 }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SHIELDER_MAGIC] =
{
    name = "buff_status_SHIELDER_MAGIC",
    shielderSingle =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/QiMenDunJia/zuoci.xml",
        res = "export/fuwen/fuwen",
        scale = 0.8,
        height = 80,
        keepUpdateTimer = true,
        showDuration = 0.1,
    },
    rotateShieldSelf = false,
    rotateParams =
    {
        [1] = { num = 6, radius = 90, period = 3 },
        [2] = { num = 4, radius = 75, period = 2.7 },
        [3] = { num = 3, radius = 60, period = 2.4 },
        [4] = { num = 2, radius = 50, period = 2.1 },
        [5] = { num = 1, radius = 40, period = 1.5 }
    },
    shielderBreak =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/QiMenDunJia/zuoci.xml",
                res = "export/shang/shang",
                height = 200,
                bind = true,
                toEnvi = true,
                events =
                {
                    { name = "BREAKING", delay = 0.2 }
                },
            }
        }
    },
    shielderBreakSplash =
    {
        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/buff/shielderMagic/fuwenbaozha.xml",
                        res = "export/fuwenbaozha/fuwenbaozha",
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "sound", file = "buff/shielderMagicBreak", delay = 0.4 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.5 }
                        }
                    }
                }
            }
        },
        hitDelay = { 0, 0.2 },
        hitSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,
        hitActDelaySinceEffect = 0.5,
        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 },
            { animation = BattleConstants.DieAnimation.CHAOS, proportion = 1 }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.DISAPPEARED] =
{
    blackHole =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/buff/disappeared/heidong.xml",
        res = "export/heidong/heidong",
        height = 150,
        bind = true,
        toEnvi = true,
        showDuration = 0.4,
        keepUpdateTimer = true
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SEAL] =
{
    hero =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/seal/yuanshu-buff.xml",
                res = "export/buff/buff",
                height = 200,
                scale = 0.8,
                bind = true,
                toEnvi = false,
                keepUpdateTimer = true
            }
        }
    },
    streak =
    {
        color = { r = 253, g = 158, b = 64 }
    },
    thief =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/buff/stealSP/xiquduifangnuqi.xml",
                    res = "export/xiquduifangnuqi/xiquduifangnuqi",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = true,
                    toEnvi = true
                }
            }
        }
    },
    explode =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/HuaQianYueXia/huaqianyuexia.xml",
        res = "export/baodian/baodian",
        sortLevel = - 1
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.STRENGTHEN_BUFF] = { }

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.STRENGTHEN_BUFF][BattleConstants.BuffId.XIN_HUAI_TIAN_XIA_SELF] =
{
    hero =
    {
        lower =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TaiJiZhenYan/longjuanfeng.xml",
                res = "export/bagua-l/bagua",
                scale = { x = 1, y = 0.9 },
                bind = true,
                toEnvi = true,
                keepUpdateTimer = true,
                sortLevel = 1
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SWORD_FEMALE] =
{
    hero =
    {
        upper =
        {
            {
                type = "action",
                file = "Data/Art/Action/battle/buff.action",
                res = "swordFemale",
                bind = true,
                toEnvi = false,
                height = 150,
                rotate = { from = { pos = { x = 0, y = 0 }, height = 150 }, to = { pos = { x = 0, y = 100 }, height = 150 } }
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SWORD_MALE] =
{
    hero =
    {
        upper =
        {
            {
                type = "action",
                file = "Data/Art/Action/battle/buff.action",
                res = "swordMale",
                bind = true,
                toEnvi = false,
                height = 150,
                rotate = { from = { pos = { x = 0, y = 0 }, height = 150 }, to = { pos = { x = 0, y = 100 }, height = 150 } }
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.EVOLVATION] = { }

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SHIFT_LOC] = { }

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SHIELDER_PHOENIX_PLUMAGE] =
{
    name = "buff_status_SHIELDER_PHOENIX_PLUMAGE",
    shielder =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/buff/phoenixPlumage/zisehudun.xml",
        res = "export/zisehudun/zisehudun",
        height = 80,
        scale = 0.7,
        keepUpdateTimer = true
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.TAUNT] =
{
    name = "buff_status_TAUNT"
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.BLOODTHIRSTY] =
{
    name = "buff_status_BLOODTHIRSTY",
    icon = "icon_debuff_shangxue",
    stackIcon = true,
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SHIELDER_KAN] =
{
    name = "buff_status_SHIELDER_KAN",

    shielderSingle =
    {
        type = "action",
        file = "Data/Art/Action/battle/buff.action",
        res = "shielderKan",
        height = 80,
        keepUpdateTimer = true,
        showDuration = 0.1
    },
    rotateShieldSelf = true,
    rotateParams =
    {
        [1] = { num = 6, radius = 90, period = 3 },
        [2] = { num = 4, radius = 75, period = 2.7 },
        [3] = { num = 3, radius = 60, period = 2.4 },
        [4] = { num = 2, radius = 50, period = 2.1 },
        [5] = { num = 1, radius = 40, period = 1.5 }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.SHIELDER_FALCHION] =
{
    name = "buff_status_SHIELDER_FALCHION",

    shielderSingle =
    {
        type = "action",
        file = "Data/Art/Action/battle/buff.action",
        res = "shielderFalchion",
        height = 80,
        scale = 0.7,
        keepUpdateTimer = true,
        showDuration = 0.1
    },
    rotateShieldSelf = false,
    rotateParams =
    {
        [1] = { num = 6, radius = 70, period = 3 },
        [2] = { num = 4, radius = 60, period = 2.7 },
        [3] = { num = 3, radius = 50, period = 2.4 },
        [4] = { num = 2, radius = 40, period = 2.1 },
        [5] = { num = 1, radius = 30, period = 1.5 }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.FIREMETEORS] =
{
    troop =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/XingRiJianLao/XingRiJianLao_shouji.xml",
                res = "shouji/shouji",
                height = BattleConfig.Troop.TROOP_HEIGHT,
                attFlipX = true,
                bind = false,
                toEnvi = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                },
                pos = { x = 0, y = 0 },
                scale = 1.5,
                delay = 2.5,
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/XingRiJianLao/XingRiJianLao_shouji.xml",
                res = "shouji/shouji",
                height = BattleConfig.Troop.TROOP_HEIGHT,
                attFlipX = true,
                bind = false,
                toEnvi = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                },
                pos = { x = 0, y = -100 },
                delay = 2.6,
                scale = 1.5,
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/XingRiJianLao/XingRiJianLao_shouji.xml",
                res = "shouji/shouji",
                height = BattleConfig.Troop.TROOP_HEIGHT,
                -- attFlipX = true,
                bind = false,
                toEnvi = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                },
                pos = { x = -100, y = 0 },
                delay = 2.7
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/XingRiJianLao/XingRiJianLao_shouji.xml",
                res = "shouji/shouji",
                height = BattleConfig.Troop.TROOP_HEIGHT,
                -- attFlipX = true,
                bind = false,
                toEnvi = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                },
                pos = { x = 0, y = 100 },
                delay = 2.8
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/XingRiJianLao/XingRiJianLao_shouji.xml",
                res = "shouji/shouji",
                height = BattleConfig.Troop.TROOP_HEIGHT,
                -- attFlipX = true,
                bind = false,
                toEnvi = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                },
                pos = { x = 100, y = 0 },
                delay = 2.9
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/XingRiJianLao/XingRiJianLao_shouji.xml",
                res = "shouji/shouji",
                height = BattleConfig.Troop.TROOP_HEIGHT,
                -- attFlipX = true,
                bind = false,
                toEnvi = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                },
                pos = { x = 100, y = 100 },
                delay = 3.0
            }
        }
    }
}

-------------------------------------------------------------------

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.EXTRA_DAMAGE_INCREASE] =
{
    name = "buff_attr_EXTRA_DAMAGE_INCREASE",
    icon = "icon_buff_shanghaijiacheng",
    troop =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/extraDamageIncrease/shanghaijiacheng.xml",
                res = "export/shanghaijiacheng/shanghaijiacheng/zisehudun",
                bind = true,
                toEnvi = false,
                height = 60
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.SKILL_EXTRA_DAMAGE_INCREASE] = BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.EXTRA_DAMAGE_INCREASE]
BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.EXTRA_DAMAGE_DECREASE] =
{
    name = "buff_attr_EXTRA_DAMAGE_DECREASE",
    icon = "icon_debuff_shanghaijiangdi"
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.REDUCE_ULTI_SKILL_DAMAGE_INCREASE] = BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.EXTRA_DAMAGE_INCREASE]
BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.REDUCE_ULTI_SKILL_DAMAGE_DECREASE] = BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.EXTRA_DAMAGE_DECREASE]

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.SKILL_EXTRA_DAMAGE_DECREASE] = BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.EXTRA_DAMAGE_DECREASE]
BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.REDUCE_DAMAGE_INCREASE] =
{
    name = "buff_attr_REDUCE_DAMAGE_INCREASE",
    icon = "icon_buff_mianshang",
    hero =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/shielder/hudun.xml",
                res = "export/dundaochu/hudun",
                bind = true,
                toEnvi = false,
                hideDelay = 0.5,
                hideDuration = 0.2,
                operations =
                {
                    { type = "sound", file = "buff/shielder" }
                }
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.SKILL_REDUCE_DAMAGE_INCREASE] = BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.REDUCE_DAMAGE_INCREASE]
BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.REDUCE_DAMAGE_DECREASE] =
{
    name = "buff_attr_REDUCE_DAMAGE_DECREASE",
    icon = "icon_debuff_mianshang",
    troop =
    {
        upper =
        {
            {
                type = "action",
                file = "Data/Art/Action/battle/buff.action",
                res = "reduceDamageDesc",
                bind = true,
                toEnvi = false,
                height = BattleConfig.Troop.TROOP_HEIGHT,
                hideDelay = 0.1,
                hideDuration = 0.2
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.SKILL_REDUCE_DAMAGE_DECREASE] = BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.REDUCE_DAMAGE_DECREASE]

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.ATT_INCREASE] =
{
    name = "buff_attr_ATT_INCREASE",
    icon = "icon_buff_gongji",
    troop =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/attIncrease/gongjilijiacheng.xml",
                res = "export/gongjilijiacheng/gongjilijiacheng",
                bind = true,
                toEnvi = false,
                height = BattleConfig.Troop.TROOP_HEIGHT,
                operations =
                {
                    { type = "sound", file = "buff/attIncrease" }
                }
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.ATT_DECREASE] =
{
    name = "buff_attr_ATT_DECREASE",
    icon = "icon_debuff_gongji",
    troop =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/attDecrease/gongjijiangdi.xml",
                res = "export/gongjijiangdid/gongjijiangdi",
                bind = false,
                toEnvi = false,
                height = BattleConfig.Troop.TROOP_HEIGHT
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.GEMEXTRA_INCREASE] = BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.ATT_INCREASE]

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.GEMEXTRA_DECREASE] = BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.ATT_DECREASE]

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.DEF_INCREASE] =
{
    name = "buff_attr_DEF_INCREASE",
    icon = "icon_buff_fangyu",
    troop =
    {
        upper =
        {
            {
                type = "action",
                file = "Data/Art/Action/battle/buff.action",
                res = "defIncr",
                bind = true,
                toEnvi = false,
                height = BattleConfig.Troop.TROOP_HEIGHT,
                hideDelay = 0.2,
                hideDuration = 0.2
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.DEF_DECREASE] =
{
    name = "buff_attr_DEF_DECREASE",
    icon = "icon_debuff_fangyu",
    troop =
    {
        upper =
        {
            {
                type = "action",
                file = "Data/Art/Action/battle/buff.action",
                res = "defDesc",
                bind = true,
                toEnvi = false,
                height = BattleConfig.Troop.TROOP_HEIGHT,
                hideDelay = 0.2,
                hideDuration = 0.2
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.CRIT_INCREASE] =
{
    name = "buff_attr_CRIT_INCREASE",
    icon = "icon_buff_baoji",
    troop =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/critIncrease/baojilvjiacheng.xml",
                res = "export/baojilvjiacheng/baojilvjiacheng",
                bind = true,
                toEnvi = true,
                height = BattleConfig.Troop.TROOP_HEIGHT
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.CRIT_DECREASE] =
{
    name = "buff_attr_CRIT_DECREASE",
    icon = "icon_debuff_baoji"
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.DODGE_INCREASE] =
{
    name = "buff_attr_DODGE_INCREASE",
    icon = "icon_buff_shanbi",
    hero =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/dodgeIncrease/shanbijiacheng.xml",
                res = "shanbijiacheng/shanbijiacheng",
                bind = true,
                toEnvi = true,
                height = BattleConfig.Troop.TROOP_HEIGHT
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.DODGE_DECREASE] =
{
    name = "buff_attr_DODGE_DECREASE",
    icon = "icon_debuff_shanbi"
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.HIT_INCREASE] =
{
    name = "buff_attr_HIT_INCREASE",
    icon = "icon_buff_mingzhong"
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.HIT_DECREASE] =
{
    name = "buff_attr_HIT_DECREASE",
    icon = "icon_debuff_mingzhong"
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.HP_INCREASE] =
{
    invisible = true
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.HP_DECREASE] =
{
    invisible = true
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.SP_INCREASE] =
{
    name = "buff_attr_SP_INCREASE",
    icon = "icon_buff_huifunuqi",
    troop =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/spIncrease/huifunuqi.xml",
                res = "export/huifunuqi/huifunuqi",
                bind = true,
                toEnvi = false,
                height = BattleConfig.Troop.TROOP_HEIGHT
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.SP_DECREASE] =
{
    invisible = true
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.ANTI_CRIT_INCREASE] =
{
    name = "buff_attr_ANTI_CRIT_INCREASE"
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.ANTI_CRIT_DECREASE] =
{
    name = "buff_attr_ANTI_CRIT_DECREASE"
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.CRIT_EXTRA_DAMAGE_INCREASE] =
{
    name = "buff_attr_CRIT_EXTRA_DAMAGE_INCREASE"
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.CRIT_EXTRA_DAMAGE_DECREASE] =
{
    name = "buff_attr_CRIT_EXTRA_DAMAGE_DECREASE"
}

BuffEffectTable.buff[BattleConstants.BuffCmdLinkingType.DAMAGE_TRANSFER] =
{
    color = cc.c3b(255,141,38)
}

BuffEffectTable.buff[BattleConstants.BuffCmdLinkingType.DAMAGE_TRANSFER][BattleConstants.BuffId.BAI_ZHAN_XIONG_SHI_ENEMY] =
{
    color = cc.c3b(255,141,38)
}

BuffEffectTable.buff[BattleConstants.BuffCmdLinkingType.DAMAGE_TRANSFER][BattleConstants.BuffId.BAI_ZHAN_XIONG_SHI_FRIEND] =
{
    color = cc.c3b(1,254,7)
}

BuffEffectTable.buff[BattleConstants.BuffCmdLinkingType.SP_TRANSFER] =
{
    color = cc.c3b(255,141,38)
}

BuffEffectTable.buff[BattleConstants.BuffCmdLinkingType.SP_TRANSFER][BattleConstants.BuffId.TAI_JI_ZHEN_YAN_ENEMY] =
{
    hero =
    {
        lower =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TaiJiZhenYan/longjuanfeng.xml",
                res = "export/bagua/bagua",
                bind = true,
                toEnvi = true,
                sortLevel = 2
            }
        }
    },
    terminal =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/TaiJiZhenYan/longjuanfeng.xml",
        res = "export/bagua/bagua",
        hideDelay = 0.8,
        hideDuration = 0.5,
        sortLevel = 2
    },
    chain =
    {
        node =
        {
            type = "dragonBones",
            file = "Data/Art/DragonBones/battle/skill/TaiJiZhenYan/longjuanfeng.xml",
            res = "export/baixian/xian"
        },
        length = 90
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdLinkingType.SP_TRANSFER][BattleConstants.BuffId.TAI_JI_ZHEN_YAN_ENEMY_AWAKE] = BuffEffectTable.buff[BattleConstants.BuffCmdLinkingType.SP_TRANSFER][BattleConstants.BuffId.TAI_JI_ZHEN_YAN_ENEMY]

-------------------------------------------------------------------

BuffEffectTable.steal = { }

BuffEffectTable.steal[BattleConstants.StealType.ATT] =
{
    streak =
    {
        color = { r = 125, g = 255, b = 100 },
    },

    thief =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/buff/stealAtt/touqugongjili.xml",
                    res = "export/touqugongjili/touqugongjili",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = true,
                    toEnvi = true
                }
            }
        }
    }
}

BuffEffectTable.steal[BattleConstants.StealType.SP] =
{
    streak =
    {
        color = { r = 253, g = 158, b = 64 }
    },

    thief =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/buff/stealSP/xiquduifangnuqi.xml",
                    res = "export/xiquduifangnuqi/xiquduifangnuqi",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = true,
                    toEnvi = true
                }
            }
        }
    }
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.BUFF_CLEANUP_DECREASE] =
{
    name = "buff_attr_BUFF_CLEANUP_DECREASE"
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.CONTROL_HIT_INCREASE] =
{
    name = "buff_attr_CONTROL_HIT_INCREASE"
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.EFFECT_INCREASE] =
{
    name = "buff_attr_EFFECT_INCREASE"
}

BuffEffectTable.buff[BattleConstants.BuffCmdAttrType.IGNORE_AVOID_INCREASE] =
{
    name = "buff_attr_IGNORE_AVOID_INCREASE"
}

BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.RELIVE] =
{
    hero =
    {
        upper =
        {
            {
                type = "action",
                file = "Data/Art/Action/effect/buff/revive_buff.action",
                res = "revive02",
                height = BattleConfig.Troop.TROOP_HEIGHT,
                bind = true,
                toEnvi = false,
                scale = 1.67,
                delay =2.6,
            },
            {
                type = "action",
                file = "Data/Art/Action/effect/buff/revive_buff.action",
                res = "revive01",
                height = BattleConfig.Troop.TROOP_HEIGHT,
                bind = true,
                toEnvi = false,
                keepUpdateTimer = true,
                scale = 1.67,
                delay =2.6,
            }
        }
    }
}

function BuffEffectTable.Patch()
    if ProductLine.UseMainland then
        BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.BLEEDING].hero.upper[1].color = cc.c4b(255, 0, 0, 255)
    else
        BuffEffectTable.buff[BattleConstants.BuffCmdStatusType.BLEEDING].hero.upper[1].color = cc.c4b(210, 0, 255, 255)
    end
end