SkillEffectTable = SkillEffectTable or { }

-- 模板
SkillEffectTable["TEMPLATE"] =
{
    -- MOVE类型会自动把英雄从部队Node中抽出到units层，在技能结束时放回部队Node
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    -- 小技能、触发技是否播放技能动作，false时：小技能英雄使用普攻动作，触发技英雄无动作
    useSkillAction = false,

    minDuration = 10,

    -- 施法后返回部队，只在MOVE类型的releaseType时生效，无此配置直接瞬移回部队
    moveAfterSkilling =
    {
        speed = 600,
        duration = 0.2,
        ease = "DoEaseIn",
        easeParams = { 4 }
    },

    ----------以下时间点从0开始-------------
    prepare =
    {
        minDuration = - 1,
        actionSkillPrepare = true,
        -- 是否播放skill_prepare动作

        heroMoves = { }
    },

    --- 以下时间点从0开始 在prepare之后处理---
    release =
    {
        minDuration = - 1,
        -- 最短施法时间

        effectsOnMe =
        {
            hero =
            {
                upper = { },
                lower = { },
                operations = { }
            }
        },
        -- 施法英雄部队动画
        effectsInSky = { },
        effectsOnGround = { },
        effectsInUnitLayer = { },

        effectsOnFriend = { },
        -- 友方部队动画
        effectsOnFriendDelay = { },
        effectsOnFriendSequence = BattleConstants.TroopSequence.SYNC,

        effectsOnEnemy = { },
        -- 敌方部队动画
        effectsOnEnemyDelay = { 1 },
        effectsOnEnemySequence = BattleConstants.TroopSequence.SYNC,

        heroMoves = { },

        events = { },
    },

    --- 以下时间点从0开始 在release之后处理---
    finish =
    {
        minDuration = 2,
    },

    -------以下时间点从release开始-----------

    buffFriendActRunWithEffect = false,
    -- 是否按照友方部队动画的delay和seq运行友方部队的actions
    buffFriendActDelay = { 1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    -- 受击delay
    hitDelay = { 1.7 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    -- 受击特效
    hitEffects = { },
    -- 当受击特效进行到什么时候开始播放受击Act
    hitActDelaySinceEffect = 0,

    -- 固定受击攻时攻击者位置，无此参数则为英雄所在位置，"target"表示受击目标位置
    attackerPos = { x = 0, y = 250 },

    -- 受击动作参数
    hittedParams = { },

    -- 死亡动作参数
    dieParams = { },

    -- 是否由SkillPlayer控制受击Act播放多段打击，true时当受击Act开始播放时不会自动按照配置播放多段，需要SkillPlayer的代码中手动调用
    controlMultiHitByPlayer = false,
    -- 当controlMultiHitByPlayer为false时生效，受击Act开始播放时会按照此参数自动播放多段
    multiHitDelays = { 0, 0.1, 0.2, 0.3 },

    -- 拆分单次Hurt表现多段打击
    multiHitTotal = 4,
    -- 不填写次次显示暴击
    multiHitCritAt = 2,

    autoCamera = BattleConstants.SkillCameraMoveType.DISABLE
}

---------------------------------------------------------------------

-- 单挑技
SkillEffectTable[BattleConstants.SkillType.SOLO] =
{
    buffFriendActDelay = { 0 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hitDelay = { 0 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0 },
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 0.5 }
    }
}

---------------------------------------------------------------------

SkillEffectTable.heroShow =
{
    lower =
    {
        {
            type = "dragonBones",
            file = "Data/Art/DragonBones/fanghuanying/fanghuanying.xml",
            res = "fanghuanying/fanghuanying",
            bind = false,
            toEnvi = false,
            operations =
            {
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.25 },
            }
        }
    }
}

---------------------------------------------------------------------

SkillEffectTable.heroAttack = { }

SkillEffectTable.heroAttack["BeatBackAttack"] =
{
    attack =
    {
    },
    hitted =
    {
        upper =
        {
            {
                type = "action",
                file = "Data/Art/Action/battle/hitted.action",
                res = "hitted1",
                height = 80,
                bind = true,
                toEnvi = false,
                operations =
                {
                    { type = "highlight" }
                }
            },
        }
    }
}

SkillEffectTable.heroAttack["MultipleAttack"] =
{
    attack =
    {
    },
    hitted =
    {
        upper =
        {
            {
                type = "action",
                file = "Data/Art/Action/battle/hitted.action",
                res = "hitted1",
                height = 80,
                bind = true,
                toEnvi = false,
                operations =
                {
                    { type = "shader", shaderType = ShaderType.to_color, shaderParmas = { cc.c3b(255, 255, 255) }, duration = 0.2, reverse = true, keep = false },
                    { type = "playBlood" }
                }
            },
        }
    }
}

SkillEffectTable.heroAttack["GatherForceAttack"] =
{
    attack =
    {
    },
    hitted =
    {
        upper =
        {
            {
                type = "action",
                file = "Data/Art/Action/battle/hitted.action",
                res = "hitted1",
                height = 80,
                bind = true,
                toEnvi = false,
                operations =
                {
                    { type = "shader", shaderType = ShaderType.to_color, shaderParmas = { cc.c3b(255, 255, 255) }, duration = 0.2, reverse = true, keep = false },
                    { type = "playBlood" }
                }
            },
        }
    }
}

---------------------------------------------------------------------

SkillEffectTable[BattleConstants.SkillType.ULTIMATE] =
{
    normal =
    {
        part1 =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/others/fireball/redyuangong.xml",
                    res = "export/shifa/shifa",
                    bind = true,
                    toEnvi = false,
                    operations =
                    {
                        { type = "sound", file = "castUltSkill" }
                    }
                }
            },
        },
        part2 =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/others/ultimateSkill/dazhao.xml",
                    res = "huoyan/huoyan",
                    delay = 0.2,
                    bind = true,
                    toEnvi = false,
                    keepUpdateTimer = true
                }
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/others/ultimateSkill/dazhao.xml",
                    res = "di/di",
                    delay = 0.2,
                    bind = true,
                    toEnvi = true,
                    keepUpdateTimer = true
                }
            }
        }
    },

    awake =
    {
        part1 =
        {
            operations =
            {
                { type = "sound", file = "castUltSkill" }
            }
        },
        part2 =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/others/ultimateSkillAwake/juexing.xml",
                    res = "export/juexingrenwu.juexing/juexingrenwu.juexing",
                    delay = 0.2,
                    bind = true,
                    toEnvi = false,
                    keepUpdateTimer = true
                }
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/others/ultimateSkillAwake/juexing.xml",
                    res = "export/juexingrenwu.juexing2/juexingrenwu.juexing2",
                    delay = 0.2,
                    bind = true,
                    toEnvi = false,
                    keepUpdateTimer = true
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/others/ultimateSkillAwake/juexing.xml",
                    res = "bagua00/bagua",
                    delay = 0.2,
                    bind = true,
                    toEnvi = true,
                    keepUpdateTimer = true
                }
            }
        }
    }
}

---------------------------------------------------------------------

SkillEffectTable[BattleConstants.SkillType.TRIGGER] =
{
    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.3 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.3 },
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 0.7 }
    }
}

-------------------------------------------------------------------

SkillEffectTable.specialEffects = { }

SkillEffectTable.specialEffects[BattleConstants.HitEquipInfo.GUARD] =
{
    hero =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/buff/shielderFire/huodun.xml",
                res = "export/huodun/huodun",
                height = 80,
                bind = true,
                toEnvi = true,
                hideDelay = 1,
                hideDuration = 0.5
            }
        }
    }
} 

---------------------------------------------------------------------

-- 普通攻击
SkillEffectTable.attack = { }

-- 弓箭兵
SkillEffectTable.attack[BattleConstants.TroopType.GONG_JIAN_BING] =
{
    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0 },
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0 },
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 0 }
    }
}

-- 投石车
SkillEffectTable.attack[BattleConstants.TroopType.TOU_SHI_CHE] =
{
    attackerPos = { loc = "target", delta = { x = 0, y = - 100 } },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.6 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    }
}

-- 轻骑兵
SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING] =
{
    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/hitted/CloseAttHitted/putonggongji.xml",
                    res = "export/putonggongji/putonggongji",
                    bind = false,
                    toEnvi = true,
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    operations =
                    {
                        -- {type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE}
                    }
                },
            }
        }
    },

    hitEffectsExtraDamage =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/hitted/CloseAttHittedExtraDamage/ewaishanghai.xml",
                    res = "export/ewaishanghai/ewaishanghai",
                    bind = false,
                    toEnvi = true,
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    operations =
                    {
                        -- {type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE}
                    }
                },
            }
        }
    },

    hitEffectsAcculumated =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/hitted/CloseAttHittedAcculumated/shouji.xml",
                    res = "export/shouji/shouji",
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                },
            }
        }
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.7 }
    }
}

SkillEffectTable.attack[BattleConstants.TroopType.DAO_DUN_BING] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.CHANG_QIANG_BING] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.JING_WEI_JUN] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.MAN_ZU_BING] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.HU_BAO_QI] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.MENG_SHOU_DUI] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.QIANG_NU_BING] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.AN_SHA_DUI] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.NU_CHE] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.HU_ZHAN_CHE] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.YUN_SHU_DUI] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.MU_NIU_LIU_MA] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.MU_REN] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.DAO_SHI] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.WU_NV] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]
SkillEffectTable.attack[BattleConstants.TroopType.ZEI_BING] = SkillEffectTable.attack[BattleConstants.TroopType.QING_QI_BING]

---------------------------------------------------------------------

-- 普通攻击-远程
SkillEffectTable.rangeAttack = { }

SkillEffectTable.rangeAttack[BattleConstants.ShotType.FIREBALL] =
{
    upper =
    {
        {
            type = "dragonBones",
            file = "Data/Art/DragonBones/battle/others/fireball/redyuangong.xml",
            res = "export/shifa/shifa",
            bind = true,
            toEnvi = true
        }
    }
}

SkillEffectTable.rangeAttack[BattleConstants.ShotType.HUGE_ARROW] =
{
    upper =
    {
        {
            type = "dragonBones",
            file = "Data/Art/DragonBones/battle/skill/HuoJianHongJi/huojianhongji.xml",
            res = "export/shouyan/yanchen",
            delay = 0.8,
            bind = false,
            toEnvi = false,
            defFlipX = true,
            defFlipY = true
        }
    }
}

---------------------------------------------------------------------

SkillEffectTable.selectedAsTarget =
{
    troop =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/others/selectTarget/gongjixueliangzuidi.xml",
                res = "gongjixueliangzuidi/gongjixueliangzuidi",
                height = 50,
                bind = true,
                toEnvi = true,
                operations =
                {
                    { type = "sound", file = "selectedAsTarget" }
                }
            }
        }
    }
}

---------------------------------------------------------------------

SkillEffectTable.skill = { }

-- 凤凰天翼
SkillEffectTable.skill[BattleConstants.SkillId.FENG_HUANG_TIAN_YI] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    operations =
    {
        { type = "sound", file = "skill/FengHuangTianYi", delay = 0.3 }
    },

    ---------------------------------------

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    ---------------------------------------

    hitDelay = { 0.8, 0.9, 1.0 },
    hitSequence = BattleConstants.TroopSequence.COLOMN_CCW,

    release =
    {
        operations =
        {
            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.8 },
        }
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/FengHuangTianYi/fenghuangtianyi2.xml",
                    res = "export/fenghuang1/fenghuang1",
                    pos = { delta = { x = 0, y = - 500 } },
                    bind = false,
                    toEnvi = true,
                    side = BattleConstants.Side.DEF
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/FengHuangTianYi/fenghuangtianyi1.xml",
                    res = "export/fenghuang5/fenghuang5",
                    pos = { delta = { x = 0, y = 500 } },
                    bind = false,
                    toEnvi = true,
                    side = BattleConstants.Side.ATT
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/FengHuangTianYi/baodian.xml",
                    res = "export/baodian/baodian",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    delay = 0.4,
                    bind = false,
                    toEnvi = true,
                    defFlipX = true,
                    defFlipY = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                    }
                }
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/FengHuangTianYi/fenghuangtianyi2.xml",
                    res = "export/dimian1/dimian2",
                    pos = { delta = { x = 0, y = - 250 } },
                    bind = false,
                    toEnvi = true,
                    side = BattleConstants.Side.DEF
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/FengHuangTianYi/fenghuangtianyi1.xml",
                    res = "export/dimian5/dimian5",
                    pos = { delta = { x = 0, y = 250 } },
                    bind = false,
                    toEnvi = true,
                    side = BattleConstants.Side.ATT
                }
            }
        }
    },
    hitActDelaySinceEffect = 0.5,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.3 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.3 },
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 0.7 }
    },

    autoCamera = BattleConstants.SkillCameraMoveType.CENTER
}

-- 涅盘
SkillEffectTable.skill[BattleConstants.SkillId.NIE_PAN] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    ---------------------------------------

    release =
    {
        effectsOnMe =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/NiePan/fenghuangfuhuo.xml",
                        res = "fuhuofenghuang/fenghuangfuhuo",
                        delay = 0.1,
                        bind = true,
                        toEnvi = true,
                        defFlipX = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.4 },
                        },
                        events =
                        {
                            { name = "REVIVE", delay = 0.6 }
                        }
                    }
                }
            }
        }
    },

    ---------------------------------------

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,
}

--孤星灭魂
SkillEffectTable.skill[BattleConstants.SkillId.GU_XING_MIE_HUN] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,
    operations =
    {
        { type = "sound", file = "skill/YinYangMieHun", delay = 0.2 }
    },

    release = 
    {
        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                res = "wuqi/wuqi",
                side = BattleConstants.Side.ATT,
                pos =  { loc = "target" },
                attFlipX = true,
                delay = 1.5,
                hideDuration = 1.2,
                bind = false,
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                res = "wuqi/wuqi",
                side = BattleConstants.Side.ATT,
                pos =  { loc = "target" },
                delay = 1.5,
                hideDuration = 1.2,
                bind = false,
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                res = "wuqi-1/wuqi-1",
                side = BattleConstants.Side.DEF,
                pos = { loc = "target" },
                delay = 1.5,
                hideDuration = 1.2,
                bind = false,
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                res = "wuqi-1/wuqi-1",
                side = BattleConstants.Side.DEF,
                pos = { loc = "target" },
                defFlipX = true,
                delay = 1.5,
                hideDuration = 1.2,
                bind = false,
            },
        },

        effectsOnEnemy = 
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/GuXinMieHun/simayi01.xml",
                        res = "luobing/luobing",
                        delay = 0.1,
                        scale = 1.2,
                        hideDuration = 0.8,
                        bind = false,
                        defFlipX = false
                    },--1
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/GuXinMieHun/simayi01.xml",
                        res = "shifa-bing/shifa-bing",
                        delay = 0.8,
                        hideDelay = 1,
                        scale = 1.2,
                        hideDuration = 0.3,
                        bind = false,
                        defFlipX = false
                    },--2
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/GuXinMieHun/simayi01.xml",
                        res = "bingbao/bingbao",
                        delay = 2.0,
                        hideDuration = 0.5,
                        scale = 1.2,
                        bind = false,
                    },--3
                },
            },
        },
        -- 敌方部队动画
        effectsOnEnemyDelay = { 0.1 },
        effectsOnEnemySequence = BattleConstants.TroopSequence.SYNC,

        camera =
        {
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, delay = 1.2 },
        },
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    -- hitDelay = { 2.2, 2.25, 2.3 },
    -- hitSequence = BattleConstants.TroopSequence.COLOMN_CCW,

    hitEffects = {},
    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 1 },
    },

    multiHitTotal = 1,
    multiHitDelays = { 1.8 },

    autoCamera = BattleConstants.SkillCameraMoveType.DISABLE
}


-- 阴阳灭魂
SkillEffectTable.skill[BattleConstants.SkillId.YIN_YANG_MIE_HUN] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    operations =
    {
        { type = "sound", file = "skill/YinYangMieHun", delay = 0.2 }
    },

    ---------------------------------------

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                        res = "jianzong/shifajian",
                        delay = 0.2,
                        bind = true,
                        toEnvi = true
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                        res = "shifa/shifa",
                        bind = true,
                        toEnvi = true
                    }
                }
            },
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                res = "wuqi/wuqi",
                delay = 1.7,
                pos = { loc = "target" },
                side = BattleConstants.Side.ATT,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 },
                    { type = "playFrozen", duration = 1.5, delay = 0.1 }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                res = "wuqi-1/wuqi-1",
                delay = 1.7,
                pos = { loc = "target" },
                side = BattleConstants.Side.DEF,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 },
                    { type = "playFrozen", duration = 1, delay = 0.1 }
                }
            }
        },

        camera =
        {
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, delay = 1.2 },
        }
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    ---------------------------------------

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1.1, 1.15, 1.2 },
    buffFriendActSequence = BattleConstants.TroopSequence.COLOMN_CCW,

    ---------------------------------------

    hitDelay = { 1.2, 1.25, 1.3 },
    hitSequence = BattleConstants.TroopSequence.COLOMN_CCW,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                    res = "shouji/shouji",
                    bind = false
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                    res = "jian/jian",
                    bind = false,
                    attFlipX = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.1 }
                    }
                }
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                    res = "dilie/dilie",
                    delay = 0.1
                }
            }
        }
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.3 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.3 },
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 0.7 }
    },

    multiHitTotal = 2,
    multiHitDelays = { 0.1, 0.6 },

    autoCamera = BattleConstants.SkillCameraMoveType.DISABLE
}

-- 勾魂决
SkillEffectTable.skill[BattleConstants.SkillId.GOU_HUN_JUE] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.YIN_YANG_MIE_HUN])

SkillEffectTable.skill[BattleConstants.SkillId.GOU_HUN_JUE].useSkillAction = true

SkillEffectTable.skill[BattleConstants.SkillId.GOU_HUN_JUE].operations = nil

SkillEffectTable.skill[BattleConstants.SkillId.GOU_HUN_JUE].release.effectsOnMe.hero.upper = nil
SkillEffectTable.skill[BattleConstants.SkillId.GOU_HUN_JUE].hitEffects.troop.upper[2] = nil

-- 秋光流萤
SkillEffectTable.skill[BattleConstants.SkillId.QIU_GUANG_LIU_YING] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    operations =
    {
        { type = "sound", file = "skill/QiuGuangLiuYing" }
    },

    ---------------------------------------

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/QiuGuangLiuYing/qiuguangliuying.xml",
                        res = "shifa/shifa",
                        bind = true,
                        toEnvi = true
                    }
                }
            },
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/QiuGuangLiuYing/qiuguangliuying.xml",
                res = "guang/guang",
                delay = 0.7,
                pos = { loc = 11, delta = { x = 0, y = 100 } },
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.2 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.4 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.6 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.8 }
                }
            }
        }
    },

    ---------------------------------------

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    ---------------------------------------

    hitDelay = { 0.8, 0.9, 1.0 },
    hitSequence = BattleConstants.TroopSequence.COLOMN_CCW,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QiuGuangLiuYing/qiuguangliuying.xml",
                    res = "dabaodian/dabaodian",
                    delay = 1.2,
                    bind = false,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                    }
                }
            },

            operations =
            {
                { type = "shakeHeight", height = 35, duration = 0.05, delay = 0.2 },
                { type = "shakeHeight", height = 35, duration = 0.05, delay = 0.4 },
                { type = "shakeHeight", height = 35, duration = 0.05, delay = 0.6 },
                { type = "shakeHeight", height = 35, duration = 0.05, delay = 0.8 }
            }
        }
    },
    hitActDelaySinceEffect = 0,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.2 }
    },

    multiHitTotal = 5,
    multiHitDelays = { 0.2, 0.4, 0.6, 0.8, 1.2 },

    autoCamera = BattleConstants.SkillCameraMoveType.CENTER
}

-- 倾国倾城
SkillEffectTable.skill[BattleConstants.SkillId.QING_GUO_QING_CHENG] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    useSkillAction = true,

    operations =
    {
        { type = "sound", file = "skill/QiuGuangLiuYing" }
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QiuGuangLiuYing/qiuguangliuying.xml",
                    res = "guang/guang",
                    scale = 0.7,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.2 },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.4 },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.6 },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.8 }
                    }
                }
            }
        }
    },
    hitActDelaySinceEffect = 0,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.2 }
    },

    multiHitTotal = 5,
    multiHitDelays = { 0.2, 0.4, 0.6, 0.8, 1.2 }
}

-- 后羿射日
SkillEffectTable.skill[BattleConstants.SkillId.HOU_YI_SHE_RI] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    operations =
    {
        { type = "sound", file = "skill/HouYiSheRi", delay = 0.1 }
    },

    ---------------------------------------

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/HouYiSheRi/houyisheti.xml",
                        res = "shifatexiao/shifa",
                        bind = true,
                        toEnvi = true,
                        defFlipX = true
                    }
                },
            },
        },

        camera =
        {
            { type = "focus", to = "hero", scale = 1.15, screenOffsetRatio = { x = - 0.1, y = - 0.2 }, hideTerrain = true },
            { type = "focus", to = "enemy", scale = 1.15, delay = 1.5, screenOffsetRatio = { x = 0.1, y = - 0.2 }, hideTerrain = true }
        },

        events =
        {
            { name = "effects_on_all_enemies", delay = 1 }
        }
    },

    finish =
    {
        camera =
        {
            { type = "unfocus", delay = 0.3 }
        }
    },

    effectsOnAllEnemies =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/HouYiSheRi/houyisheti.xml",
                    res = "gantanhaozong/gantanhao",
                    bind = true,
                    toEnvi = false,
                    height = BattleConfig.Troop.TROOP_HEIGHT
                }
            }
        }
    },

    ---------------------------------------

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    ---------------------------------------

    hitDelay = { 2.2 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/HouYiSheRi/houyisheti.xml",
                    res = "shouji/shouji",
                    bind = false,
                    attFlipX = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                    }
                }
            }
        }
    },
    hitActDelaySinceEffect = 0.1,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.3 },
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 0.7 }
    },

    autoCamera = BattleConstants.SkillCameraMoveType.DISABLE
}

-- 一骑当千
SkillEffectTable.skill[BattleConstants.SkillId.YI_QI_DANG_QIAN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0,
    },

    operations =
    {
        { type = "sound", file = "skill/YiQiDangQian" }
    },

    ---------------------------------------

    prepare =
    {
        action = false,

        heroMoves =
        {
            { type = "to", delay = 0.2, pos = { loc = "target", delta = { x = 0, y = - 400 } }, speed = 800, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/YiQiDangQian/wanmabenteng.xml",
                        res = "chongfeng/chongfeng",
                        height = 45,
                        bind = true,
                        defFlipX = true,
                        defFlipY = true
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/YiQiDangQian/wanmabenteng.xml",
                        res = "tuowei/tuowei",
                        bind = true,
                        defFlipX = true,
                        defFlipY = true
                    }
                }
            },
        }
    },

    finish =
    {
        minDuration = 0.3
    },

    ---------------------------------------

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    ---------------------------------------

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/YiQiDangQian/wanmabenteng.xml",
                    res = "hhit/shouji",
                    bind = false,
                    attFlipX = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                }
            }
        }
    },
    hitActDelaySinceEffect = 0.1,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    },

    heroSkillActionSide = BattleConstants.Side.BOTH
}

-- 火龙降世
SkillEffectTable.skill[BattleConstants.SkillId.HUO_LONG_JIANG_SHI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", delay = 0.2, pos = { x = 0, y = - 50 }, duration = 0.15, action = false }
        }
    },

    ---------------------------------------

    release =
    {
        events =
        {
            { name = "HIT", delay = 1.5 }
        }
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/long1.xml",
                    res = "export/long1/long",
                    rotate =
                    {
                        from = { pos = { loc = "target", delta = { x = 0, y = - 100 } } },
                        to = { pos = { loc = "target" } },
                        delta = 15
                    },
                    side = BattleConstants.Side.DEF
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/long2-5.xml",
                    res = "export/long2-5/long2-5",
                    rotate =
                    {
                        from = { pos = { loc = "target", delta = { x = 0, y = 100 } } },
                        to = { pos = { loc = "target" } },
                        delta = 20 - 180
                    },
                    side = BattleConstants.Side.ATT
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/shouji.xml",
                    res = "export/shouji/shouji",
                    delay = 0.7,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                }
            }
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 0.7 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    ---------------------------------------

    hitActDelaySinceEffect = 0.7,

    attackerPos = { loc = "target", delta = { x = 0, y = - 100 } },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.8 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.8 },
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0 },
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 0 }
    },

    ---------------------------------------

    preloadsForTroopsOtherSkill =
    {
        { type = "dragonBones", file = "Data/Art/DragonBones/battle/buff/shielderFire/huodun.xml" }
    }
}

-- 琴心剑胆
SkillEffectTable.skill[BattleConstants.SkillId.QIN_XIN_JIAN_DAN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    useSkillAction = true,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", delay = 0.2, pos = { x = 0, y = - 50 }, duration = 0.15, action = false }
        }
    },

    ---------------------------------------

    release =
    {
        minDuration = 3.0,

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/long1.xml",
                delay = 1.8,
                pos = { loc = 11, delta = { x = - 210, y = 170 } },
                rotate =
                {
                    from = { pos = { loc = 11, delta = { x = - 210, y = 70 } } },
                    to = { pos = { loc = 11, delta = { x = - 210, y = 170 } } },
                    delta = 15
                },
                res = "export/long1/long",
                side = BattleConstants.Side.ATT
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/long2-5.xml",
                delay = 1.8,
                pos = { loc = 2, delta = { x = - 210, y = - 170 } },
                rotate =
                {
                    from = { pos = { loc = 11, delta = { x = - 210, y = 270 } } },
                    to = { pos = { loc = 11, delta = { x = - 210, y = 170 } } },
                    delta = 20 - 180
                },
                res = "export/long2-5/long2-5",
                side = BattleConstants.Side.DEF
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/shouji.xml",
                res = "export/shouji/shouji",
                pos = { loc = 11, delta = { x = - 210, y = 170 } },
                delay = 2.5,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/long1.xml",
                delay = 1.5,
                pos = { loc = 11, delta = { x = - 70, y = 140 } },
                rotate =
                {
                    from = { pos = { loc = 11, delta = { x = - 70, y = 40 } } },
                    to = { pos = { loc = 11, delta = { x = - 70, y = 140 } } },
                    delta = 15
                },
                res = "export/long1/long",
                side = BattleConstants.Side.ATT
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/long2-5.xml",
                delay = 1.5,
                pos = { loc = 2, delta = { x = - 70, y = - 140 } },
                rotate =
                {
                    from = { pos = { loc = 11, delta = { x = - 70, y = 240 } } },
                    to = { pos = { loc = 11, delta = { x = - 70, y = 140 } } },
                    delta = 20 - 180
                },
                res = "export/long2-5/long2-5",
                side = BattleConstants.Side.DEF
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/shouji.xml",
                res = "export/shouji/shouji",
                pos = { loc = 11, delta = { x = - 70, y = 140 } },
                delay = 2.2,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/long1.xml",
                delay = 1.5,
                pos = { loc = 11, delta = { x = 70, y = 140 } },
                rotate =
                {
                    from = { pos = { loc = 11, delta = { x = 70, y = 40 } } },
                    to = { pos = { loc = 11, delta = { x = 70, y = 140 } } },
                    delta = 15
                },
                res = "export/long1/long",
                side = BattleConstants.Side.ATT
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/long2-5.xml",
                delay = 1.5,
                pos = { loc = 2, delta = { x = 70, y = - 140 } },
                rotate =
                {
                    from = { pos = { loc = 11, delta = { x = 70, y = 240 } } },
                    to = { pos = { loc = 11, delta = { x = 70, y = 140 } } },
                    delta = 20 - 180
                },
                res = "export/long2-5/long2-5",
                side = BattleConstants.Side.DEF
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/shouji.xml",
                res = "export/shouji/shouji",
                pos = { loc = 11, delta = { x = 70, y = 140 } },
                delay = 2.2,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/long1.xml",
                delay = 1.8,
                pos = { loc = 11, delta = { x = 210, y = 170 } },
                rotate =
                {
                    from = { pos = { loc = 11, delta = { x = 210, y = 70 } } },
                    to = { pos = { loc = 11, delta = { x = 210, y = 170 } } },
                    delta = 15
                },
                res = "export/long1/long",
                side = BattleConstants.Side.ATT
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/long2-5.xml",
                delay = 1.8,
                pos = { loc = 2, delta = { x = 210, y = - 170 } },
                rotate =
                {
                    from = { pos = { loc = 11, delta = { x = 210, y = 270 } } },
                    to = { pos = { loc = 11, delta = { x = 210, y = 170 } } },
                    delta = 20 - 180
                },
                res = "export/long2-5/long2-5",
                side = BattleConstants.Side.DEF
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/shouji.xml",
                res = "export/shouji/shouji",
                pos = { loc = 11, delta = { x = 210, y = 170 } },
                delay = 2.5,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
        }
    },

    hitDelay = { 2.4 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1.6 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    attackerPos = { loc = "target", delta = { x = 0, y = - 100 } },

    hittedParams = SkillEffectTable.skill[BattleConstants.SkillId.HUO_LONG_JIANG_SHI].hittedParams,
    dieParams = SkillEffectTable.skill[BattleConstants.SkillId.HUO_LONG_JIANG_SHI].dieParams,
}

-- 火龙护身
SkillEffectTable.skill[BattleConstants.SkillId.HUO_LONG_HU_SHEN] =
{
    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/buff/shielderFire/huodun.xml",
                        res = "export/huodun/huodun",
                        height = 80,
                        scale = 0.7,
                        bind = true,
                        toEnvi = true,
                        showDuration = 0.2,
                        hideDelay = 0.8,
                        hideDuration = 0.3
                    }
                }
            }
        }
    }
}

-- 花前月下
SkillEffectTable.skill[BattleConstants.SkillId.HUA_QIAN_YUE_XIA] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    operations =
    {
        { type = "sound", file = "skill/HuaQianYueXia", delay = 0.2 }
    },

    ---------------------------------------

    release =
    {
        minDuration = 3,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/HuaQianYueXia/huaqianyuexia.xml",
                        res = "shifa /shifa",
                        height = 60,
                        bind = false
                    }
                }
            },

        },
        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuaQianYueXia/huaqianyuexia.xml",
                res = "shouji/shouji",
                delay = 1.6,
                pos = { loc = 11, delta = { x = 0, y = 100 } },
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.1 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.3 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.5 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.7 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.9 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 1.1 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 1.2 }
                }
            }
        },

        camera =
        {
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, delay = 1.6 }
        }
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    ---------------------------------------

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 3.2, 3.4 },
    buffFriendActSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,

    ---------------------------------------

    hitDelay = { 1.6, 1.8 },
    hitSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,

    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 0.5 }
    },

    multiHitTotal = 4,
    multiHitDelays = { 0.4, 0.6, 0.8, 1.0 },

    autoCamera = BattleConstants.SkillCameraMoveType.DISABLE
}

-- 玄音策
SkillEffectTable.skill[BattleConstants.SkillId.XIAN_YIN_CE] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.HUA_QIAN_YUE_XIA])

SkillEffectTable.skill[BattleConstants.SkillId.XIAN_YIN_CE].useSkillAction = true

SkillEffectTable.skill[BattleConstants.SkillId.XIAN_YIN_CE].operations = nil

SkillEffectTable.skill[BattleConstants.SkillId.XIAN_YIN_CE].release.effectsInSky = nil
SkillEffectTable.skill[BattleConstants.SkillId.XIAN_YIN_CE].release.effectsOnEnemy =
{
    troop =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuaQianYueXia/huaqianyuexia.xml",
                res = "shouji/shouji",
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.1 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.3 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.5 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.7 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.9 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 1.1 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 1.2 }
                }
            }
        }
    }
}
SkillEffectTable.skill[BattleConstants.SkillId.XIAN_YIN_CE].release.effectsOnEnemyDelay = { 1.6 }
SkillEffectTable.skill[BattleConstants.SkillId.XIAN_YIN_CE].release.effectsOnEnemySequence = BattleConstants.TroopSequence.SYNC

-- 撼岳碎石
SkillEffectTable.skill[BattleConstants.SkillId.HAN_YUE_SUI_YAN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        speed = 2000,
    },

    ---------------------------------------

    prepare =
    {
        minDuration = 0.3,

        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 400 } }, speed = 1600, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/HanYueSuiYan/hanyuesuishi.xml",
                        res = "export/shifadilie/shifadilie",
                        delay = 0.3,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "sound", file = "skill/HanYueSuiYan_1" },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    },
                }
            }
        },

        heroMoves =
        {
            { type = "to", delay = 0.5, pos = { loc = "target", delta = { x = 0, y = 150 } }, duration = 0.6, ease = "DoEaseIn", easeParams = { 2 }, action = false }
        }
    },

    effectsOnEnemyDelay = { 0 },
    effectsOnEnemySequence = BattleConstants.TroopSequence.SYNC,

    ---------------------------------------

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 0.7 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    ---------------------------------------

    hitDelay = { 0.35 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/HanYueSuiYan/hanyuesuishi.xml",
                    res = "export/shouji1/shouji1",
                    bind = false,
                    toEnvi = false,
                    hideDelay = 0.5,
                    operations =
                    {
                        { type = "shakeScreen", delay = 0.5, amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/HanYueSuiYan/hanyuesuishi.xml",
                    res = "export/shouji2/shouji2",
                    bind = false,
                    toEnvi = true,
                    delay = 0.5,
                    operations =
                    {
                        { type = "sound", file = "skill/HanYueSuiYan_2" },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/HanYueSuiYan/hanyuesuishi.xml",
                    res = "export/baodian2/baodian2",
                    delay = 0.5,
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = false,
                    toEnvi = true
                }
            }
        }
    },
    hitActDelaySinceEffect = 0.5,

    attackerPos = { loc = "target", delta = { x = 0, y = - 150 } },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.8 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    }
}

-- 贴山靠
SkillEffectTable.skill[BattleConstants.SkillId.TIE_SHAN_KAO] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.HAN_YUE_SUI_YAN])

SkillEffectTable.skill[BattleConstants.SkillId.TIE_SHAN_KAO].useSkillAction = true

SkillEffectTable.skill[BattleConstants.SkillId.TIE_SHAN_KAO].release.heroMoves =
{
    { type = "to", delay = 0.5, pos = { loc = "target" }, duration = 0.4, ease = "DoEaseIn", easeParams = { 2 }, action = false }
}

SkillEffectTable.skill[BattleConstants.SkillId.TIE_SHAN_KAO].hitDelay = { 1.0 }
SkillEffectTable.skill[BattleConstants.SkillId.TIE_SHAN_KAO].hitSequence = BattleConstants.TroopSequence.SYNC
SkillEffectTable.skill[BattleConstants.SkillId.TIE_SHAN_KAO].hitActDelaySinceEffect = 0
SkillEffectTable.skill[BattleConstants.SkillId.TIE_SHAN_KAO].hitEffects =
{
    troop =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HanYueSuiYan/hanyuesuishi.xml",
                res = "export/baodian2/baodian2",
                height = BattleConfig.Troop.TROOP_HEIGHT,
                bind = false,
                toEnvi = true
            }
        }
    }
}

-- 阴魂冲天
SkillEffectTable.skill[BattleConstants.SkillId.YIN_HUN_CHONG_TIAN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    operations =
    {
        { type = "sound", file = "skill/YinHunChongTian" }
    },

    ---------------------------------------

    prepare =
    {
        actionSkillPrepare = true,

        effectsOnMe =
        {
            hero =
            {
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/YinHunChongTian/yinhunchongtian.xml",
                        res = "export/shifa/shifa",
                        bind = true,
                        toEnvi = true
                    }
                }
            }
        },

        heroMoves =
        {
            { type = "to", delay = 0.6, pos = { loc = "target", delta = { x = 0, y = - 300 } }, duration = 0.2, action = true, skillMove = true }
        }
    },

    release =
    {
        minDuration = 2.2,
    },

    ---------------------------------------

    hitDelay = { 0.2 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/YinHunChongTian/yinhunchongtian.xml",
                    res = "export/shouji/shouji",
                    delay = 0.15,
                    bind = false,
                    attFlipX = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/YinHunChongTian/yinhunchongtian.xml",
                    res = "shouji/xiao-shouji",
                    delay = 0.5,
                    bind = false
                }
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/YinHunChongTian/yinhunchongtian.xml",
                    res = "export/shouji-di/shouji-di",
                    delay = 0.2,
                    bind = false
                }
            }
        }
    },
    hitActDelaySinceEffect = 0.3,

    hittedParams = { },
    dieParams = { },

    multiHitTotal = 4,
    multiHitDelays = { 0, 0.25, 0.5, 0.75 }
}

-- 冤魂缠绕
SkillEffectTable.skill[BattleConstants.SkillId.YUAN_HUN_CHAN_RAO] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    useSkillAction = true,

    release =
    {
        events =
        {
            { name = "TRANSFER_TO_TARGET", delay = 0 },
            { name = "ATTACK", delay = 0.5 },
            { name = "TRANSFER_BACK", delay = 2.2 }
        }
    },

    magicPlace =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/YinHunChongTian/yinhunchongtian.xml",
        res = "export/shifa/shifa"
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/YinHunChongTian/yinhunchongtian.xml",
                    res = "export/shouji/shouji",
                    scale = { x = - 0.7, y = 0.7 },
                    delay = 0,
                    bind = false,
                    attFlipX = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/YinHunChongTian/yinhunchongtian.xml",
                    res = "shouji/xiao-shouji",
                    delay = 0.35,
                    bind = false
                }
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/YinHunChongTian/yinhunchongtian.xml",
                    res = "export/shouji-di/shouji-di",
                    scale = 0.7,
                    delay = 0.05,
                    bind = false
                }
            }
        }
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.6 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.BACK, proportion = 1 }
    },

    heroSkillActionSide = BattleConstants.Side.DEF
}

-- 蓄势待发
SkillEffectTable.skill[BattleConstants.SkillId.XU_SHI_DAI_FA] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    operations =
    {
        { type = "sound", file = "skill/XuShiDaiFa" }
    },

    ---------------------------------------

    release =
    {
        minDuration = 2,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/XuShiDaiFa/xushidaifa.xml",
                        res = "shifa/shifa",
                        side = BattleConstants.Side.ATT,
                        bind = true,
                        toEnvi = true
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/XuShiDaiFa/xushidaifa.xml",
                        res = "shifa-5/shifa-5",
                        side = BattleConstants.Side.DEF,
                        bind = true,
                        toEnvi = true
                    }
                }
            }
        },

        camera =
        {
            { type = "focus", to = "hero", scale = 1.15, screenOffsetRatio = { x = 0, y = - 0.3 }, hideTerrain = true },
            { type = "unfocus", delay = 1.7 }
        }
    },

    ---------------------------------------

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hitDelay = { 0 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects = { },
    hitActDelaySinceEffect = 0.1,

    hittedParams = { },
    dieParams = { },

    autoCamera = BattleConstants.SkillCameraMoveType.DISABLE,

    preloadsForTroopsOtherSkill =
    {
        { type = "dragonBones", file = "Data/Art/DragonBones/battle/hitted/CloseAttHittedAcculumated/shouji.xml" }
    }
}

-- 武神降临
SkillEffectTable.skill[BattleConstants.SkillId.WU_SHEN_JIANG_LIN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/WuShenJiangLin", delay = 0.5 }
    },

    moveAfterSkilling =
    {
        duration = 0,
    },

    ---------------------------------------

    prepare =
    {
        minDuration = 0.2,

        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 350 } }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WuShenJiangLin/wushenjianglin.xml",
                        res = "shifadi/shifadi",
                        delay = 0.1,
                        bind = true,
                        toEnvi = true
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WuShenJiangLin/wushenjianglin.xml",
                        res = "wushen-1/wushen-1",
                        height = - 230,
                        delay = 0.1,
                        side = BattleConstants.Side.ATT,
                        bind = true,
                        toEnvi = true
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WuShenJiangLin/wushenjianglin.xml",
                        res = "wushen-5/wushen-5",
                        height = - 230,
                        delay = 0.1,
                        side = BattleConstants.Side.DEF,
                        bind = true,
                        toEnvi = true
                    }
                }
            }
        },

        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = 100 } }, delay = 0.6, duration = 1.0, action = false }
        }
    },


    ---------------------------------------

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hitDelay = { 0.4 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/WuShenJiangLin/wushenjianglin.xml",
                    res = "fan diyidao/shouji-R",
                    bind = false,
                    side = BattleConstants.Side.ATT,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/WuShenJiangLin/wushenjianglin.xml",
                    res = "dao/daoguang1",
                    bind = false,
                    side = BattleConstants.Side.DEF,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/WuShenJiangLin/wushenjianglin.xml",
                    res = "dao 2/dao 2",
                    delay = 0.6,
                    bind = false,
                    attFlipX = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                }
            }
        }
    },
    hitActDelaySinceEffect = 0,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.8 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 5 },
        { animation = BattleConstants.DieAnimation.BACK, proportion = 1 },
    },

    multiHitTotal = 2,
    multiHitDelays = { 0.15, 0.6 }
}

-- 武神斩
SkillEffectTable.skill[BattleConstants.SkillId.WU_SHEN_ZHAN] =
{
    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WuShenJiangLin/wushenjianglin.xml",
                        res = "dao 2/dao 2",
                        delay = 0.5,
                        pos = { x = 0, y = 100 },
                        height = 60,
                        scale = 0.7,
                        bind = false,
                        defFlipX = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    }
                }
            }
        }
    }
}

-- 霸王虎吼
SkillEffectTable.skill[BattleConstants.SkillId.BA_WANG_HU_HOU] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        speed = 8000,
    },

    operations =
    {
        { type = "sound", file = "skill/BaWangHuHou" }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = - 20 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        minDuration = 1.7,

        effectsOnMe =
        {
            hero =
            {
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaWangHuHou/bawanghuhou.xml",
                        res = "export/shifa/shifa",
                        bind = true,
                        toEnvi = true
                    }
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/BaWangHuHou/bawanghuhou.xml",
                res = "export/qibing-1/qibing",
                delay = 0.6,
                side = BattleConstants.Side.ATT,
                hideDelay = 0.3,
                hideDuration = 0.2,
                pos = { x = 0, y = 0 },
                moves =
                {
                    { type = "to", pos = { x = 0, y = 500 }, duration = 0.5 }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/BaWangHuHou/bawanghuhou.xml",
                res = "export/hutou-1/hutou",
                delay = 0.65,
                side = BattleConstants.Side.ATT,
                hideDelay = 0.3,
                hideDuration = 0.2,
                pos = { x = 0, y = 20 },
                height = 80,
                moves =
                {
                    { type = "to", pos = { x = 0, y = 700 }, duration = 0.5 }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/BaWangHuHou/bawanghuhou.xml",
                res = "export/qibing-5/qibing-5",
                delay = 0.6,
                side = BattleConstants.Side.DEF,
                hideDelay = 0.3,
                hideDuration = 0.2,
                pos = { x = 0, y = 0 },
                moves =
                {
                    { type = "to", pos = { x = 0, y = - 500 }, duration = 0.5 }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/BaWangHuHou/bawanghuhou.xml",
                res = "export/hutou-5/hutou-5",
                delay = 0.65,
                side = BattleConstants.Side.DEF,
                hideDelay = 0.3,
                hideDuration = 0.2,
                pos = { x = 0, y = - 20 },
                height = 80,
                moves =
                {
                    { type = "to", pos = { x = 0, y = - 700 }, duration = 0.5 }
                }
            },

            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/BaWangHuHou/bawanghuhou.xml",
                res = "export/baodian/baodian",
                delay = 0.85,
                pos = { loc = 11 },
                height = 80,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },

            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/BaWangHuHou/bawanghuhou.xml",
                res = "export/longjuanfeng/xuanfeng",
                delay = 0.9,
                pos = { loc = 11, delta = { x = - 50, y = 50 } },
                moves =
                {
                    { type = "to", pos = { loc = 10, delta = { x = - 50, y = 50 } }, duration = 0.85 }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/BaWangHuHou/bawanghuhou.xml",
                res = "export/longjuanfeng/xuanfeng",
                delay = 0.9,
                pos = { loc = 11, delta = { x = 0, y = 150 } },
                scale = { x = - 1, y = 1 },
                moves =
                {
                    { type = "to", pos = { loc = 14, delta = { x = 0, y = 80 } }, duration = 0.8 }
                },
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.2 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.4 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.6 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.7 }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/BaWangHuHou/bawanghuhou.xml",
                res = "export/longjuanfeng/xuanfeng",
                delay = 0.9,
                pos = { loc = 11, delta = { x = 50, y = 50 } },
                moves =
                {
                    { type = "to", pos = { loc = 12, delta = { x = 50, y = 50 } }, duration = 0.9 }
                }
            },
        }
    },

    ---------------------------------------

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hitDelay = { 0.85 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects = { },
    hitActDelaySinceEffect = 0,

    hittedParams = { },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 }
    },

    multiHitTotal = 7,
    multiHitDelays = { 0, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7 },
}

-- 霸王虎吼2
SkillEffectTable.skill[BattleConstants.SkillId.BA_WANG_HU_HOU_2] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        speed = 8000,
    },

    operations =
    {
        { type = "sound", file = "skill/BaWangHuHou" }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = -70}, duration = 0.1, action = false }
        }
    },

    release =
    {   

        effectsInSky =
        {
            
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/BaWangHuHou2/bawanghuhou2.xml",
                res = "daoguang/daoguang",
                pos = { loc = 0, delta = { x = -120, y = 160}  }, --x = -200, y = 400
                attFlipX = false,
                attFlipY = true,
                defFlipX = false,
                defFlipY = false,
                rotate = {rotate = 90},
                delay = 0.8,
                hideDelay = 2,
                hideDuration = 0.2,
                timer = 0.0001,
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/BaWangHuHou2/bawanghuhou2.xml",
                res = "daoguang/daoguang",
                pos = { x = 0, y = 100 },
                attFlipX = true,
                attFlipY = true,
                delay = 1.8,
                hideDelay = 2,
                hideDuration = 0.2,
                timer = 0.0001,
            },
        },
        events =
        {
            { name = "ATTACK_STAGE_1", delay = 1.8 },
            { name = "ATTACK_STAGE_2", delay = 4 }
        }
    },

    finish =
    {},

    vortex =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/HaiXiaoFengJuan/haixiaofengjuan.xml",
        res = "export/shouji/shouji",
        vortexParams =
        {
            velocity = 2 * math.pi,
            radius = 40,
            altitude = 800,
            avatatInProbability = 0.3,
            seek = 3000,
            gravity = 2000,
            duration = 1.4
        }
    },

    hitDelay = { 0, 0.1, 0.2 },
    hitSequence = BattleConstants.TroopSequence.LEFT_TO_RIGHT,

    controlMultiHitByPlayer = true,

    multiHitTotal = 9,

    hitted1 = { },

    hitted2 = {
        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 }
        },
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 2.8 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC
}

-- 猛虎啸
SkillEffectTable.skill[BattleConstants.SkillId.MENG_HU_XIAO] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    useSkillAction = true,

    moveAfterSkilling =
    {
        speed = 8000,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 250 } }, duration = 0.1, action = false }
        }
    },

    ---------------------------------------

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaWangHuHou/bawanghuhou.xml",
                        res = "export/qibing-1/qibing",
                        delay = 0.6,
                        bind = false,
                        toEnvi = true,
                        side = BattleConstants.Side.ATT,
                        hideDelay = 0.3,
                        hideDuration = 0.2,
                        pos = { x = 0, y = 20 },
                        moves =
                        {
                            { type = "by", pos = { x = 0, y = 400 }, duration = 0.5 }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaWangHuHou/bawanghuhou.xml",
                        res = "export/hutou-1/hutou",
                        delay = 0.65,
                        bind = false,
                        toEnvi = true,
                        side = BattleConstants.Side.ATT,
                        hideDelay = 0.3,
                        hideDuration = 0.2,
                        pos = { x = 0, y = 40 },
                        height = 80,
                        moves =
                        {
                            { type = "by", pos = { x = 0, y = 600 }, duration = 0.5 }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaWangHuHou/bawanghuhou.xml",
                        res = "export/qibing-5/qibing-5",
                        delay = 0.6,
                        bind = false,
                        toEnvi = true,
                        side = BattleConstants.Side.DEF,
                        hideDelay = 0.3,
                        hideDuration = 0.2,
                        pos = { x = 0, y = - 20 },
                        moves =
                        {
                            { type = "by", pos = { x = 0, y = - 400 }, duration = 0.5 }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaWangHuHou/bawanghuhou.xml",
                        res = "export/hutou-5/hutou-5",
                        delay = 0.65,
                        bind = false,
                        toEnvi = true,
                        side = BattleConstants.Side.DEF,
                        hideDelay = 0.3,
                        hideDuration = 0.2,
                        pos = { x = 0, y = - 40 },
                        height = 80,
                        moves =
                        {
                            { type = "by", pos = { x = 0, y = - 600 }, duration = 0.5 }
                        }
                    }
                }
            }
        }
    },

    ---------------------------------------

    hitDelay = { 0.7 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaWangHuHou/bawanghuhou.xml",
                    res = "export/baodian/baodian",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                },
            },
        }
    },
    hitActDelaySinceEffect = 0,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.8 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 5 },
        { animation = BattleConstants.DieAnimation.BACK, proportion = 1 },
    },
}

-- 龙皇天降
SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG] = { }
SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG].base =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/LongHuangTianJiang", delay = 0 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    { },

    release =
    {
        minDuration = 2.6,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                        res = "export/shifa-daoguang-1/shifa-daoguang-1",
                        delay = 0.3,
                        bind = true,
                        toEnvi = false,
                        side = BattleConstants.Side.ATT
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                        res = "shifa-daoguang-5/shifa-daoguang-5",
                        delay = 0.3,
                        bind = true,
                        toEnvi = false,
                        side = BattleConstants.Side.DEF
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                        res = "daoguang2/daoguang2",
                        delay = 1.6,
                        bind = true,
                        toEnvi = true,
                        defFlipX = true
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                        res = "export/shifa-di/shifa-di",
                        bind = true,
                        toEnvi = true
                    },
                    {
                        type = "action",
                        file = "Data/Art/Action/role/hero/guanyu.action",
                        res = "mapao_1",
                        delay = 1.4,
                        hideDelay = 0.8,
                        hideDuration = 0.2,
                        bind = false,
                        side = BattleConstants.Side.ATT,
                        moves =
                        {
                            { type = "by", pos = { x = 0, y = 400 }, duration = 0.8 }
                        }
                    },
                    {
                        type = "action",
                        file = "Data/Art/Action/role/hero/guanyu.action",
                        res = "mapao_5",
                        delay = 1.4,
                        hideDelay = 0.8,
                        hideDuration = 0.2,
                        bind = false,
                        side = BattleConstants.Side.DEF,
                        moves =
                        {
                            { type = "by", pos = { x = 0, y = - 400 }, duration = 0.8 }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                        res = "export/shifa02/shifa02",
                        delay = 2.0,
                        bind = true,
                        toEnvi = false
                    },
                    {
                        type = "action",
                        file = "Data/Art/Action/role/hero/guanyu.action",
                        res = "mapao_5",
                        delay = 2.1,
                        showDuration = 0.2,
                        hideDelay = 0.8,
                        pos = { delta = { x = 0, y = 400 } },
                        scale = 1.3,
                        bind = false,
                        side = BattleConstants.Side.ATT,
                        moves =
                        {
                            { type = "by", pos = { x = 0, y = - 400 }, duration = 0.8 }
                        }
                    },
                    {
                        type = "action",
                        file = "Data/Art/Action/role/hero/guanyu.action",
                        res = "mapao_1",
                        delay = 2.1,
                        showDuration = 0.2,
                        hideDelay = 0.8,
                        pos = { delta = { x = 0, y = - 400 } },
                        scale = 1.3,
                        bind = false,
                        side = BattleConstants.Side.DEF,
                        moves =
                        {
                            { type = "by", pos = { x = 0, y = 400 }, duration = 0.8 }
                        }
                    },
                }
            }
        },
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 2.5 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hitDelay = { 0, 0.01, 0.02, 0.03, 0.04, 0.05 },
    hitSequence = BattleConstants.TroopSequence.FIXED,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shoujidaoguang-5/shoujidaoguang-5",
                    delay = 0.75,
                    bind = false,
                    side = BattleConstants.Side.ATT,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shoujidaoguang-1/shoujidaoguang-1",
                    delay = 0.75,
                    bind = false,
                    side = BattleConstants.Side.DEF,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shouji-shang/shouji-shang",
                    delay = 1.65,
                    bind = false,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shouji-shang/shouji-shang",
                    delay = 1.9,
                    bind = false,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shouji02/shouji02",
                    delay = 2.3,
                    bind = false,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                }
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shouji-di/shouji-di",
                    delay = 1.6,
                    bind = false
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shouji-di/shouji-di",
                    delay = 1.9,
                    bind = false
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shouji-di/shouji-di",
                    delay = 2.3,
                    bind = false
                }
            }
        }
    },
    hitActDelaySinceEffect = 0,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 1 },
    },

    multiHitTotal = 4,
    multiHitDelays = { 0.75, 1.65, 1.9, 2.4 },
}
SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG].singleTargetVersion = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG].base)
SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG].singleTargetVersion.prepare.heroMoves =
{
    { type = "to", pos = { loc = "target", delta = { x = 0, y = - 350 } }, duration = 0.1, action = false }
}
SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG].singleTargetVersion.release.heroMoves =
{
    { type = "to", pos = { loc = "target", delta = { x = 0, y = - 220 } }, delay = 0.8, duration = 0.7, action = false }
}
SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG].multiTargetVersion = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG].base)
SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG].multiTargetVersion.prepare.heroMoves =
{
    { type = "to", pos = { x = 0, y = - 60 }, duration = 0.1, action = false }
}
SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG].multiTargetVersion.release.heroMoves =
{
    { type = "to", pos = { x = 0, y = 70 }, delay = 0.8, duration = 0.7, action = false }
}

-- 龙皇天降 剧情
SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG_STORY] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG].singleTargetVersion)

-- 龙皇天降 剧情 斩杀
SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG_STORY].executeVersion =
{
    heroPos = { x = 0, y = - 200 },
    targetHeroPos = { x = 0, y = 150 },

    operations =
    {
        { type = "sound", file = "skill/LongHuangTianJiang", delay = 0 }
    },

    release =
    {
        minDuration = 2.6,

        effectsOnMe = SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG_STORY].release.effectsOnMe,

        heroMoves =
        {
            { type = "by", pos = { x = 0, y = 130 }, delay = 0.8, duration = 0.7, action = false, actionStreak = { deltaDist = 30, color = cc.c4b(0, 255, 0, 127), fadeOutDuration = 1 } }
        }
    },

    hitDelay = { 0 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects =
    {
        hero =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shoujidaoguang-5/shoujidaoguang-5",
                    delay = 0.75,
                    bind = false,
                    side = BattleConstants.Side.ATT,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                        { type = "playBlood" }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shoujidaoguang-1/shoujidaoguang-1",
                    delay = 0.75,
                    bind = false,
                    side = BattleConstants.Side.DEF,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                        { type = "playBlood" }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shouji-shang/shouji-shang",
                    delay = 1.65,
                    bind = false,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK },
                        { type = "playBlood" }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shouji-shang/shouji-shang",
                    delay = 1.9,
                    bind = false,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK },
                        { type = "playBlood" }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shouji02/shouji02",
                    delay = 2.3,
                    bind = false,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                        { type = "playBlood" }
                    }
                }
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shouji-di/shouji-di",
                    delay = 1.6,
                    bind = false
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shouji-di/shouji-di",
                    delay = 1.9,
                    bind = false
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LongHuangTianJiang/longhuangjiangshi.xml",
                    res = "export/shouji-di/shouji-di",
                    delay = 2.3,
                    bind = false
                }
            }
        }
    },
    hitActDelaySinceEffect = SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG_STORY].hitActDelaySinceEffect,

    hittedParams =
    {
        { animation = BattleConstants.DieAnimation.NONE, proportion = 1 }
    },

    dieParams =
    {
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 0.5 },
        -- { animation = BattleConstants.DieAnimation.CHAOS, proportion = 1, params = { limitChaosPos = false } }
    },

    multiHitTotal = SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG_STORY].multiHitTotal,
    multiHitDelays = SkillEffectTable.skill[BattleConstants.SkillId.LONG_HUANG_TIAN_JIANG_STORY].multiHitDelays
}

-- 七进七出
SkillEffectTable.skill[BattleConstants.SkillId.QI_JIN_QI_CHU] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/QiJinQiChu", delay = 0.1 }
    },

    ---------------------------------------

    release =
    {
        minDuration = 2.6,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/QiJinQiChu/qijinqichu.xml",
                        res = "export/fazhen-guang/fazhen-guang",
                        bind = false
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/QiJinQiChu/qijinqichu.xml",
                        res = "export/fazhen/fazhen",
                        bind = false
                    },
                }
            }
        },

        events =
        {
            { name = "START", delay = 0.6 },
        }
    },

    dirt =
    {
        lower =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/QiJinQiChu/qijinqichu.xml",
                res = "export/shifa-tu/yanchen",
                delay = 0.1,
                bind = false,
                defFlipX = true
            }
        }
    },
    ghost =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/QiJinQiChu/qijinqichu.xml",
                res = "shou/shou",
                bind = false,
                toEnvi = true
            }
        }
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QiJinQiChu/qijinqichu.xml",
                    res = "duocigongji/duocigongji",
                    bind = false,
                    height = BattleConfig.Troop.TROOP_HEIGHT
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QiJinQiChu/qijinqichu.xml",
                    res = "export/zhongji/zhongji",
                    delay = 1.5,
                    bind = false,
                    height = BattleConfig.Troop.TROOP_HEIGHT
                }
            },
            operations =
            {
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.1 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.4 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.7 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.9 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 1.1 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 1.6 },

                { type = "shakeHeight", height = 60, duration = 0.05, delay = 0.1 },
                { type = "shakeHeight", height = 60, duration = 0.05, delay = 0.4 },
                { type = "shakeHeight", height = 60, duration = 0.05, delay = 0.7 },
                { type = "shakeHeight", height = 60, duration = 0.05, delay = 0.9 },
                { type = "shakeHeight", height = 60, duration = 0.05, delay = 1.1 },
                { type = "shakeHeight", height = 60, duration = 0.05, delay = 1.6 }
            }
        }
    },
    hitActDelaySinceEffect = 0,

    hittedParams = { },
    dieParams = { },

    multiHitTotal = 7,
    multiHitDelays = { 0.1, 0.4, 0.7, 0.9, 1.1, 1.3, 1.5 }
}

-- 百战百胜
SkillEffectTable.skill[BattleConstants.SkillId.BAI_ZHAN_BAI_SHENG] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "zhaozilong-bishaji", delay = 0.1 }
    },

    ---------------------------------------

    release =
    {
        minDuration = 2.5,

        effectsOnMe =
        {
            hero =
            {
                -- upper =
                -- {   
                --     {
                --         type = "dragonBones",
                --         file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack02_1.xml",
                --         res = "shifang/attack_02_1",
                --         delay = 0.3,
                --         pos = {x = -100, 100},
                --         bind = false,
                --         defFlipX = false
                --     }
                -- },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack01_1.xml",
                        res = "longbajiutian_attack01/attack01_1",
                        delay = 0.2,
                        bind = false,
                    },
                }
            }
        },

        events =
        {
            { name = "RLEASE_DRAGON", delay = 0.1 },
        },
        effectsInUnitLayer = {
                    {
                        type = "action",
                        file = "Data/Art/Action/battle/bawanglongjiutian_long.action",
                        res = "shouji",
                        scale = 3,
                        pos = { x = 320, y = -1200 },--(-1400
                        height = 500,
                        delay = 0.8,
                        hideDelay = 0.8,
                        hideDuration = 0.1,
                        rotate = {rotate = -35},
                        defFlipX = true,
                        moves =
                        {
                            { type = "to", pos =  { loc = 11, delta = { x = 320, y = 1200 } }, duration = 1 }
                        },
                        -- moves =
                        -- {
                        --     { type = "by", pos = { loc = 11, delta = { x = 0, y = 1800 } }, delay = 0.1, duration = 1 }
                        -- },
                        -- operations =
                        -- {
                        --     { type = "moveHeight", height = 550, delay = 0.5, duration = 0.5 }
                        -- }
                    },
        }
    },

    -- dirt =
    -- {   
    --     upper =
    --     {   
    --         {
    --             type = "dragonBones",
    --             file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack02_1.xml",
    --             res = "shifang/attack_02_1",
    --             delay = 0.3,
    --             bind = false,
    --             defFlipX = false
    --         }
    --     },

    --     lower =
    --     {
    --         {
    --             type = "dragonBones",
    --             file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack01_1.xml",
    --             res = "longbajiutian_attack01/attack01_1",
    --             delay = 0.1,
    --             bind = false,
    --             defFlipX = false
    --         }
    --     }
    -- },

    dragon =
    {
        [BattleConstants.Side.ATT] = 
        {
            upper =
            {   
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack02_1.xml",
                    res = "shifang/attack_02_1",
                    pos =  { loc = 2, delta = { x = 0, y = 0 } },
                    delay = 0,
                    hideDuration = 0.8,
                    bind = false,
                    defFlipX = false
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 1,
                --     pos = {x = 0, y = 0},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
                {
                    type = "action",
                    file = "Data/Art/Action/battle/bawanglongjiutian_long.action",
                    res = "shouji",
                    scale = 3,
                    bind = false,
                    toEnvi = true,
                    attFlipY = true,
                    defFlipX = true,
                    defFlipY = true,
                    -- pos = { x = 320, y = 1500 },
                    hideDelay = 0.8,
                    hideDuration = 0.1,
                    pos =  { loc = 15, delta = { x = 50, y = 1200 } },
                    delay = 1.8,
                    rotate = {rotate = 165},
                    moves =
                    {
                        { type = "to", pos = { loc = 1, delta = { x = -300, y = -1200 } }, delay = 0.1, duration = 1 }
                    },
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 2,
                --     pos = {x = -50, y = 100},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
                {
                    type = "action",
                    file = "Data/Art/Action/battle/bawanglongjiutian_long.action",
                    res = "shouji",
                    bind = false,
                    scale = 3,
                    toEnvi = false,
                    attFlipY = false,
                    defFlipX = true,
                    pos = { loc = 1, delta = { x = -300, y = -600 } },
                    delay = 2.8,
                    hideDelay = 0.8,
                    hideDuration = 0.1,
                    rotate = {rotate = -10},
                    moves =
                    {
                        { type = "to", pos = { loc = 15, delta = { x = 400, y = 900 } }, delay = 0.1, duration = 1 }
                    },
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 3,
                --     pos = {x = 100, y = 0},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
                {
                    type = "action",
                    file = "Data/Art/Action/battle/bawanglongjiutian_long.action",
                    res = "shouji",
                    scale = 3,
                    bind = false,
                    toEnvi = false,
                    -- attFlipX = false,
                    attFlipY = true,
                    defFlipY = true,
                    defFlipX = true,
                    pos = { loc = 11, delta = { x = -500, y = 2400 } },
                    delay = 3.8,--3.6,
                    hideDelay = 0.8,
                    hideDuration = 0.1,
                    rotate = {rotate = 140},
                    moves =
                    {
                        { type = "to", pos = { loc = 1, delta = { x = 320, y = -1400 } }, delay = 0.1, duration = 1 }
                    },
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 4,
                --     pos = {x = -100, y = 100},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
            },
            lower = {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 1,
                    pos = {x = 0, y = 0},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 2,
                    pos = {x = -100, y = 150},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 3,
                    pos = {x = 100, y = 100},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 4,
                    pos = {x = -100, y = 100},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
            },
        },
        [BattleConstants.Side.DEF] = 
        {
            upper =
            {   
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack02_1.xml",
                    res = "shifang/attack_02_1",
                    pos =  { loc = 1, delta = { x = 150, y = -600 } },
                    delay = 0,
                    bind = false,
                    defFlipY = true,
                    defFlipX = true
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 1,
                --     pos = {x = 0, y = 0},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
                {
                    type = "action",
                    file = "Data/Art/Action/battle/bawanglongjiutian_long.action",
                    res = "shouji",
                    scale = 3,
                    bind = false,
                    toEnvi = true,
                    attFlipY = true,
                    defFlipX = true,
                    defFlipY = true,
                    -- pos = { x = 320, y = 1500 },
                    hideDelay = 0.8,
                    hideDuration = 0.1,
                    pos =  { loc = 15, delta = { x = -400, y = 1200 } },
                    delay = 1.8,
                    rotate = {rotate = 165},
                    moves =
                    {
                        { type = "to", pos = { loc = 1, delta = { x = 400, y = -1200 } }, delay = 0.1, duration = 1 }
                    },
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 2.2,
                --     pos = {x = -50, y = 100},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
                {
                    type = "action",
                    file = "Data/Art/Action/battle/bawanglongjiutian_long.action",
                    res = "shouji",
                    scale = 3,
                    bind = false,
                    toEnvi = false,
                    attFlipY = false,
                    defFlipX = true,
                    pos = { loc = 1, delta = { x = 500, y = -1200 } },
                    delay = 2.8,
                    hideDelay = 0.8,
                    hideDuration = 0.1,
                    rotate = {rotate = -10},
                    moves =
                    {
                        { type = "to", pos = { loc = 15, delta = { x = -600, y = 900 } }, delay = 0.1, duration = 1 }
                    },
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 3.2,
                --     pos = {x = 100, y = 0},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
                {
                    type = "action",
                    file = "Data/Art/Action/battle/bawanglongjiutian_long.action",
                    res = "shouji",
                    scale = 3,
                    bind = false,
                    toEnvi = false,
                    -- attFlipX = false,
                    attFlipY = true,
                    defFlipY = true,
                    defFlipX = true,
                    pos = { loc = 11, delta = { x = 400, y = 2400 } },
                    delay = 3.8,--3.6,
                    hideDelay = 0.8,
                    hideDuration = 0.1,
                    rotate = {rotate = 140},
                    moves =
                    {
                        { type = "to", pos = { loc = 1, delta = { x = 0, y = -1400 } }, delay = 0.1, duration = 1 }
                    },
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 4.2,
                --     pos = {x = -50, y = 50},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
            },
            lower = {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 1,
                    pos = {x = -50, y = 0},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 2.2,
                    pos = {x = -50, y = 100},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 3.2,
                    pos = {x = -100, y = 100},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 4.2,
                    pos = {x = 0, y = 0},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
            },
        },
    },

    dragon_macro =
    {
        [BattleConstants.Side.ATT] = 
        {
            upper =
            {   
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack02_1.xml",
                    res = "shifang/attack_02_1",
                    pos =  { loc = 2, delta = { x = -300, y = 0 } },
                    delay = 0,
                    rotate = {rotate = -10},
                    bind = false,
                    defFlipX = false
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 1,
                --     pos = {x = -350, y = 0},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
                {
                    type = "action",
                    file = "Data/Art/Action/battle/bawanglongjiutian_long.action",
                    res = "shouji",
                    scale = 3,
                    bind = false,
                    toEnvi = true,
                    attFlipY = true,
                    defFlipX = true,
                    defFlipY = true,
                    -- pos = { x = 320, y = 1500 },
                    hideDelay = 0.8,
                    hideDuration = 0.1,
                    pos =  { loc = 15, delta = { x = 50, y = 1200 } },
                    delay = 1.8,
                    rotate = {rotate = 165},
                    moves =
                    {
                        { type = "to", pos = { loc = 1, delta = { x = -300, y = -1200 } }, delay = 0.1, duration = 1 }
                    },
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 2,
                --     pos = {x = -50, y = 100},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
                {
                    type = "action",
                    file = "Data/Art/Action/battle/bawanglongjiutian_long.action",
                    res = "shouji",
                    scale = 3,
                    bind = false,
                    toEnvi = false,
                    attFlipY = false,
                    defFlipX = true,
                    pos = { loc = 1, delta = { x = -300, y = -600 } },
                    delay = 2.8,
                    hideDelay = 0.8,
                    hideDuration = 0.1,
                    rotate = {rotate = -10},
                    moves =
                    {
                        { type = "to", pos = { loc = 15, delta = { x = 400, y = 900 } }, delay = 0.1, duration = 1 }
                    },
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 3,
                --     pos = {x = 100, y = 0},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
                {
                    type = "action",
                    file = "Data/Art/Action/battle/bawanglongjiutian_long.action",
                    res = "shouji",
                    scale = 3,
                    bind = false,
                    toEnvi = false,
                    -- attFlipX = false,
                    attFlipY = true,
                    defFlipY = true,
                    defFlipX = true,
                    pos = { loc = 11, delta = { x = -500, y = 2400 } },
                    delay = 3.8,--3.6,
                    hideDelay = 0.8,
                    hideDuration = 0.1,
                    rotate = {rotate = 140},
                    moves =
                    {
                        { type = "to", pos = { loc = 1, delta = { x = 320, y = -1400 } }, delay = 0.1, duration = 1 }
                    },
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 4,
                --     pos = {x = -50, y = 50},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
            },
            lower = {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 1,
                    pos = {x = -350, y = 0},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 2,
                    pos = {x = -50, y = 100},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 3,
                    pos = {x = 100, y = 0},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 4,
                    pos = {x = -50, y = 50},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
            },
        },
        [BattleConstants.Side.DEF] = 
        {
            upper =
            {   
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack02_1.xml",
                    res = "shifang/attack_02_1",
                    pos =  { loc = 1, delta = { x = 150, y = -600 } },
                    delay = 0,
                    bind = false,
                    defFlipY = true,
                    defFlipX = true
                },
                --{
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 1,
                --     pos = {x = -150, y = 0},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
                {
                    type = "action",
                    file = "Data/Art/Action/battle/bawanglongjiutian_long.action",
                    res = "shouji",
                    scale = 3,
                    bind = false,
                    toEnvi = true,
                    attFlipY = true,
                    defFlipX = true,
                    defFlipY = true,
                    -- pos = { x = 320, y = 1500 },
                    hideDelay = 0.8,
                    hideDuration = 0.1,
                    pos =  { loc = 15, delta = { x = -400, y = 1200 } },
                    delay = 1.8,
                    rotate = {rotate = 165},
                    moves =
                    {
                        { type = "to", pos = { loc = 1, delta = { x = 400, y = -1200 } }, delay = 0.1, duration = 1 }
                    },
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 2.2,
                --     pos = {x = -50, y = 100},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
                {
                    type = "action",
                    file = "Data/Art/Action/battle/bawanglongjiutian_long.action",
                    res = "shouji",
                    scale = 3,
                    bind = false,
                    toEnvi = false,
                    attFlipY = false,
                    defFlipX = true,
                    pos = { loc = 1, delta = { x = 500, y = -2000 } },
                    delay = 2.8,
                    hideDelay = 0.8,
                    hideDuration = 0.1,
                    rotate = {rotate = -10},
                    moves =
                    {
                        { type = "to", pos = { loc = 15, delta = { x = -600, y = 900 } }, delay = 0.1, duration = 1 }
                    },
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 3.2,
                --     pos = {x = 100, y = 0},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
                {
                    type = "action",
                    file = "Data/Art/Action/battle/bawanglongjiutian_long.action",
                    res = "shouji",
                    scale = 3,
                    bind = false,
                    toEnvi = false,
                    -- attFlipX = false,
                    attFlipY = true,
                    defFlipY = true,
                    defFlipX = true,
                    pos = { loc = 11, delta = { x = 400, y = 2400 } },
                    delay = 3.8,--3.6,
                    hideDelay = 0.8,
                    hideDuration = 0.1,
                    rotate = {rotate = 140},
                    moves =
                    {
                        { type = "to", pos = { loc = 1, delta = { x = 0, y = -1400 } }, delay = 0.1, duration = 1 }
                    },
                },
                -- {
                --     type = "dragonBones",
                --     file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                --     res = "longbajiutian_attack03/attack03",
                --     delay = 4.2,
                --     pos = {x = -50, y = 50},
                --     height = BattleConfig.Troop.TROOP_HEIGHT,
                -- },
            },
            lower = {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 1,
                    pos = {x = -200, y = 50},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 2.2,
                    pos = {x = -50, y = 100},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 3.2,
                    pos = {x = -50, y = 0},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/longbajiutian_attack03.xml",
                    res = "longbajiutian_attack03/attack03",
                    delay = 4.2,
                    pos = {x = -50, y = 50},
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                },
            },
        },
    },



    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QiJinQiChu/qijinqichu.xml",
                    res = "duocigongji/duocigongji",
                    bind = false,
                    height = BattleConfig.Troop.TROOP_HEIGHT
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QiJinQiChu/qijinqichu.xml",
                    res = "export/zhongji/zhongji",
                    delay = 1.5,
                    bind = false,
                    height = BattleConfig.Troop.TROOP_HEIGHT
                }
            },
            operations =
            {
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.1 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.4 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.7 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.9 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 1.1 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 1.6 },

                { type = "shakeHeight", height = 60, duration = 0.05, delay = 0.1 },
                { type = "shakeHeight", height = 60, duration = 0.05, delay = 0.4 },
                { type = "shakeHeight", height = 60, duration = 0.05, delay = 0.7 },
                { type = "shakeHeight", height = 60, duration = 0.05, delay = 0.9 },
                { type = "shakeHeight", height = 60, duration = 0.05, delay = 1.1 },
                { type = "shakeHeight", height = 60, duration = 0.05, delay = 1.6 }
            }
        }
    },
    hitActDelaySinceEffect = 0,

    hittedParams = { },
    dieParams = { },

    multiHitTotal = 7,
    multiHitDelays = { 0.1, 0.3, 0.5, 0.7, 0.9, 1.1, 1.3 }
}


-- -- 百战百胜
-- SkillEffectTable.skill[BattleConstants.SkillId.BAI_ZHAN_BAI_SHENG] =
-- {
--     releaseType = BattleConstants.SkillReleaseType.MOVE,

--     operations =
--     {
--         { type = "sound", file = "skill/QiJinQiChu", delay = 0.1 }
--     },

--     ---------------------------------------

--     release =
--     {
--         minDuration = 2.6,

--         effectsOnMe =
--         {
--             hero =
--             {
--                 upper =
--                 {
--                     {
--                         type = "dragonBones",
--                         file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/long.xml",
--                         res = "long/long",
--                         bind = false,
--                         toEnvi = true,
--                         scale = 1.43,
--                         pos = { loc = 2, delta = { x = 0, y = - 80 } },
--                         hideDelay = 0.6,
--                         hideDuration = 0.2,
--                         side = BattleConstants.Side.ATT,
--                         rotate =
--                         {
--                             from = { pos = { loc = 2, delta = { x = -875, y = 0 } } },
--                             to = { pos = { loc = 11, delta = { x = 0, y = 0 } } },
--                             delta = - 30,
--                         },
--                         moves =
--                         {
--                             { type = "to", pos = { loc = "target", delta = { x = 0, y = -150 }}, duration = 0.6 },
--                         },
--                     },
--                     {
--                         type = "dragonBones",
--                         file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/long.xml",
--                         res = "long/long",
--                         bind = false,
--                         toEnvi = true,
--                         scale = 1.43,
--                         pos = { loc = 11, delta = { x = 0, y = - 80 } },
--                         hideDelay = 0.6,
--                         hideDuration = 0.2,
--                         defFlipY = true,
--                         side = BattleConstants.Side.DEF,
--                         rotate =
--                         {
--                             from = { pos = { loc = 11, delta = { x = -875, y = 0 } } },
--                             to = { pos = { loc = 2, delta = { x = 0, y = 0 } } },
--                             delta = 120,
--                         },
--                         moves =
--                         {
--                             { type = "to", pos = { loc = "target", delta = { x = 0, y = -150 }}, duration = 0.6 },
--                         },
--                     },
--                 }
--             }
--         },

--         events =
--         {
--             { name = "RLEASE_DRAGON", delay = 0.5 },
--         }
--     },

--     hitEffects =
--     {
--         troop =
--         {
--             upper =
--             {
--                 {
--                     type = "dragonBones",
--                     file = "Data/Art/DragonBones/battle/skill/QiJinQiChu/qijinqichu.xml",
--                     res = "duocigongji/duocigongji",
--                     bind = true,
--                     height = BattleConfig.Troop.TROOP_HEIGHT
--                 },
--                 {
--                     type = "dragonBones",
--                     file = "Data/Art/DragonBones/battle/skill/QiJinQiChu/qijinqichu.xml",
--                     res = "export/zhongji/zhongji",
--                     delay = 1.5,
--                     bind = false,
--                     height = BattleConfig.Troop.TROOP_HEIGHT
--                 }
--             },
--             operations =
--             {
--                 { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.1 },
--                 { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.4 },
--                 { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.7 },
--                 { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.9 },
--                 { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 1.1 },
--                 { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 1.6 },

--                 { type = "shakeHeight", height = 60, duration = 0.05, delay = 0.1 },
--                 { type = "shakeHeight", height = 60, duration = 0.05, delay = 0.4 },
--                 { type = "shakeHeight", height = 60, duration = 0.05, delay = 0.7 },
--                 { type = "shakeHeight", height = 60, duration = 0.05, delay = 0.9 },
--                 { type = "shakeHeight", height = 60, duration = 0.05, delay = 1.1 },
--                 { type = "shakeHeight", height = 60, duration = 0.05, delay = 1.6 }
--             }
--         }
--     },

--     dragonAtt =
--     {
--         type = "dragonBones",
--         file = "Data/Art/DragonBones/battle/skill/BaiZhanBaiSheng/long.xml",
--         res = "long/long",
--         scale = 1.43,
--         -- showDuration = 0.1,
--         -- hideDelay = 1.3,
--         -- hideDuration = 0.2,
--         rotate = { rotate = -35 },
--         moves =
--         {
--             { type = "to", pos = { loc = 28, delta = { x = 0, y = 1000 }}, duration = 1 },
--             { type = "to", pos = { loc = 3, delta = { x = 0, y = -1000 }}, duration = 1 },
--             { type = "to", pos = { loc = 28, delta = { x = 0, y = 1000 }}, duration = 1 },
--             { type = "to", pos = { loc = 3, delta = { x = 0, y = -1000 }}, duration = 1 },
--             { type = "to", pos = { loc = 28, delta = { x = 0, y = 1000 }}, duration = 1 },
--             { type = "to", pos = { loc = 3, delta = { x = 0, y = -1000 }}, duration = 1 },
--             { type = "to", pos = { loc = 28, delta = { x = 0, y = 1000 }}, duration = 1 },
--         },
--         operations =
--         {
--             { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
--         }
--     },
--     hitActDelaySinceEffect = 0,

--     hittedParams = { },
--     dieParams = { },

--     multiHitTotal = 7,
--     multiHitDelays = { 0.1, 0.4, 0.7, 0.9, 1.1, 1.3, 1.5 }
-- }

-- 三连狂斩
SkillEffectTable.skill[BattleConstants.SkillId.SAN_LIAN_KUANG_ZHAN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    operations =
    {
        { type = "sound", file = "skill/SanLianKuangZhan", delay = 0 }
    },

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 250 } }, duration = 0.1, action = false }
        }
    },

    release =
    {
        minDuration = 2.0,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/SanLianKuangZhan/sanlianzhan.xml",
                        res = "export/sanlianzhan.diyidao/daoguang1-1",
                        delay = 0.3,
                        bind = true,
                        toEnvi = true,
                        events =
                        {
                            { name = "hitted1" }
                        },
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        },
                        side = BattleConstants.Side.ATT
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/SanLianKuangZhan/sanlianzhan.xml",
                        res = "export/sanlianzhan.diyidaofan/daoguang1-5",
                        delay = 0.3,
                        bind = true,
                        toEnvi = true,
                        events =
                        {
                            { name = "hitted1" }
                        },
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        },
                        side = BattleConstants.Side.DEF
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/SanLianKuangZhan/sanlianzhan.xml",
                        res = "export/sanlianzhan.dierdao/daoguang2-1",
                        delay = 0.8,
                        bind = true,
                        toEnvi = true,
                        events =
                        {
                            { name = "hitted2", delay = 0.05 }
                        },
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        },
                        side = BattleConstants.Side.ATT
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/SanLianKuangZhan/sanlianzhan.xml",
                        res = "export/sanlianzhan.dierdaofan/daoguang2-5",
                        delay = 0.8,
                        bind = true,
                        toEnvi = true,
                        events =
                        {
                            { name = "hitted1", delay = 0.05 }
                        },
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        },
                        side = BattleConstants.Side.DEF
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/SanLianKuangZhan/sanlianzhan.xml",
                        res = "export/sanlianzhan.juqi/juqi",
                        delay = 1.3,
                        height = 250,
                        bind = true,
                        toEnvi = true,
                        events =
                        {
                            { name = "hitted2", delay = 0.35 }
                        }
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/SanLianKuangZhan/sanlianzhan.xml",
                        res = "export/sanlianzhan.tiaoqiyan/yanchen",
                        delay = 1.2,
                        bind = false
                    }
                }
            }
        },
    },

    hitted1 = { },
    hitted2 =
    {
        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/SanLianKuangZhan/sanlianzhan.xml",
                        res = "export/sanlianzhan.shoujihe/zhongji",
                        bind = false,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    },
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/SanLianKuangZhan/sanlianzhan.xml",
                        res = "export/sanlianzhan.dilie/dilie",
                        bind = false
                    }
                }
            }
        },

        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
        },
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1.7 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 }
    },

    controlMultiHitByPlayer = true,

    multiHitTotal = 3,
}

-- 孤军奋战
SkillEffectTable.skill[BattleConstants.SkillId.GU_JUN_FEN_ZHAN] =
{
    hitEffects = SkillEffectTable.skill[BattleConstants.SkillId.SAN_LIAN_KUANG_ZHAN].hitted2.hitEffects
}

-- 万钧破浪
SkillEffectTable.skill[BattleConstants.SkillId.WAN_JUN_PO_LANG] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    operations =
    {
        { type = "sound", file = "skill/WanJunPoLang", delay = 0 }
    },

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 350 }, side = BattleConstants.Side.ATT }, duration = 0.1, action = false, side = BattleConstants.Side.ATT },
            { type = "to", pos = { loc = "target", delta = { x = 0, y = 150 }, side = BattleConstants.Side.DEF }, duration = 0.1, action = false, side = BattleConstants.Side.DEF }
        }
    },

    release =
    {
        minDuration = 2.5,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WanJunPoLang/wanlangpojun.xml",
                        res = "export/wan jun po lang PNG.liu xing zhuan/daoguang1",
                        delay = 0.5,
                        bind = true,
                        toEnvi = true,
                        defFlipX = true,
                        sortLevel = 0,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.1 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.45 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.7 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 1.1 }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WanJunPoLang/wanlangpojun.xml",
                        res = "export/wan jun po lang PNG.jiao xia yan/jiao",
                        delay = 0.7,
                        bind = true,
                        toEnvi = true,
                        sortLevel = 1
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WanJunPoLang/wanlangpojun.xml",
                        res = "export/wan jun po lang PNG.ju qi/huiju",
                        delay = 1.7,
                        bind = true,
                        toEnvi = true,
                        height = 75
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WanJunPoLang/wanlangpojun.xml",
                        res = "export/wan jun po lang PNG.gong ji/daoguang2",
                        delay = 1.95,
                        bind = true,
                        toEnvi = true,
                        defFlipX = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    }
                }
            }
        },
    },

    hitDelay = { 0.2 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/WanJunPoLang/wanlangpojun.xml",
                    res = "export/wan jun po lang PNG.liantiao/liantiao",
                    bind = true,
                    toEnvi = true
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/WanJunPoLang/wanlangpojun.xml",
                    res = "export/wan jun po lang PNG.shui/shui",
                    delay = 1.8,
                    bind = true,
                    toEnvi = true
                }
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/WanJunPoLang/wanlangpojun.xml",
                    res = "export/wan jun po lang PNG.zhen fa/fazhen",
                    bind = true,
                    toEnvi = true
                }
            }
        }
    },
    hitActDelaySinceEffect = 0,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.2 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 }
    },

    multiHitTotal = 5,
    multiHitDelays = { 0.4, 0.75, 1.0, 1.4, 1.8 }
}

-- 大浪淘沙
SkillEffectTable.skill[BattleConstants.SkillId.DA_LANG_TAO_SHA] = table.copy(SkillEffectTable.skill[BattleConstants.SkillId.WAN_JUN_PO_LANG])

SkillEffectTable.skill[BattleConstants.SkillId.DA_LANG_TAO_SHA].useSkillAction = true

SkillEffectTable.skill[BattleConstants.SkillId.DA_LANG_TAO_SHA].hitEffects =
{
    troop =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/WanJunPoLang/wanlangpojun.xml",
                res = "export/wan jun po lang PNG.shui/shui",
                delay = 1.8,
                bind = true,
                toEnvi = true
            }
        },
        lower =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/WanJunPoLang/wanlangpojun.xml",
                res = "export/wan jun po lang PNG.zhen fa/fazhen",
                bind = true,
                toEnvi = true
            }
        }
    }
}


-- 乾坤圣水
SkillEffectTable.skill[BattleConstants.SkillId.QIAN_KUN_SHENG_SHUI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    operations =
    {
        { type = "sound", file = "skill/QianKunShengShui", delay = 0.1 }
    },

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        minDuration = 3.2,
    },

    hitDelay = { 1.1, 1.3, 1.5 },
    hitSequence = BattleConstants.TroopSequence.COLOMN_CW,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QianKunShengShui/qiankunshengshui.xml",
                    res = "export/shouji/shouji",
                    bind = true,
                    toEnvi = false,
                    defFlipX = true,
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 1.4 }
                    }
                }
            }
        }
    },
    hitActDelaySinceEffect = 0,

    hittedParams = { },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 }
    },

    multiHitTotal = 2,
    multiHitDelays = { 0, 1.5 }
}

-- 天道封魔
SkillEffectTable.skill[BattleConstants.SkillId.TIAN_DAO_FENG_MO] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.QIAN_KUN_SHENG_SHUI])

SkillEffectTable.skill[BattleConstants.SkillId.TIAN_DAO_FENG_MO].releaseType = BattleConstants.SkillReleaseType.IN_PLACE
SkillEffectTable.skill[BattleConstants.SkillId.TIAN_DAO_FENG_MO].useSkillAction = true

SkillEffectTable.skill[BattleConstants.SkillId.TIAN_DAO_FENG_MO].operations = nil

SkillEffectTable.skill[BattleConstants.SkillId.TIAN_DAO_FENG_MO].prepare = nil

-- 饕餮吞天
SkillEffectTable.skill[BattleConstants.SkillId.TAO_TIE_TUN_TIAN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/TaoTieTunTian", delay = 0.1 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/TaoTieTunTian/taotietuntian.xml",
                        res = "export/taotietuntian-PNG.yanwu/yanwu",
                        delay = 0.6,
                        bind = false
                    }
                }
            }
        },

        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 250 } }, delay = 0.6, duration = 0.25, jump = 500, action = false }
        }
    },

    hitDelay = { 0.85 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects =
    {
        hero =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/TaoTieTunTian/taotietuntian.xml",
                    res = "export/taotietuntian-PNG.dilie1/dilie1",
                    bind = false,
                    side = BattleConstants.Side.DEF,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/TaoTieTunTian/taotietuntian.xml",
                    res = "export/taotietuntian-PNG5.dilie1/dilie1-5",
                    bind = false,
                    side = BattleConstants.Side.ATT,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                },
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/TaoTieTunTian/taotietuntian.xml",
                    res = "export/taotietuntian-PNG.dilie2/dilie2",
                    bind = false,
                    side = BattleConstants.Side.DEF
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/TaoTieTunTian/taotietuntian.xml",
                    res =
                    "export/taotietuntian-PNG5.dilie2/dilie2-5",
                    bind = false,
                    side = BattleConstants.Side.ATT
                }
            }
        },
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/TaoTieTunTian/taotietuntian.xml",
                    res = "export/taotietuntian-PNG.baodian1/baoji",
                    delay = 0.4,
                    bind = false
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/TaoTieTunTian/taotietuntian.xml",
                    res = "export/taotietuntian-PNG.baodian1/baoji",
                    delay = 0.65,
                    bind = false
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/TaoTieTunTian/taotietuntian.xml",
                    res = "export/taotietuntian-PNG.baodian1/baoji",
                    delay = 0.9,
                    bind = false,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                }
            }
        }
    },
    hitActDelaySinceEffect = 0,

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1.7 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.2 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 }
    },

    multiHitTotal = 4,
    multiHitDelays = { 0, 0.35, 0.6, 0.85 }
}

-- 花容月貌
SkillEffectTable.skill[BattleConstants.SkillId.HUA_RONG_YUE_MAO] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/BiYueXiuHua", delay = 0.1 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    release =
    {
        effectsOnFriend =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/HuaRongYueMao/diaochan_shifa.xml",
                        res = "shifa/shifa",
                        timer = 0.0001,
                        scale = 1.5,
                        bind = false
                    },
                }
            }
        },
        effectsOnFriendDelay = { 0 },
        effectsOnFriendSequence = BattleConstants.TroopSequence.SYNC,

        heroMoves =
        {
            { type = "to", pos = { loc = 11, delta = { x = 0, y = 80 } }, delay = 1.0, duration = 0.6, jump = 340, action = false }
        },        

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuaRongYueMao/diaochan_shifa.xml",
                res = "moon/moon",
                pos = { x = 0, y = 0 },
                height = 500,
                delay = 1,
                hideDelay = 1.3,
                hideDuration = 0.2,
                moves =
                {
                    { type = "to", pos = { loc = 11, delta = { x = 0, y = 200 } }, delay = 0.3, duration = 0.5 }
                },
                operations =
                {
                    { type = "moveHeight", height = 50, delay = 0.3, duration = 0.5 }
                }
            }
        },
    },

    hitDelay = { 1.5 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects =
    {
        hero =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/HuaRongYueMao/diaochan_shouji.xml",
                    res = "export/baokai/baokai",
                    bind = false,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                },
            },
        },
    },
    hitActDelaySinceEffect = 0,

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1.7 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams = {},
    dieParams = {},

    -- moon =
    -- {
    --     type = "dragonBones",
    --     file = "Data/Art/DragonBones/battle/skill/HuaRongYueMao/diaochan_shifa.xml",
    --     res = "moon/moon",
    --     bind = false,
    --     scale = 1.2,
    --     showDuration = 0.1,
    --     hideDelay = 1.3,
    --     hideDuration = 0.2,
    --     height = 600,
    --     pos = {x = 0, y = 0};
    --     moves =
    --     {
    --         { type = "to", pos = { loc = 11, delta = { x = 0, y = 250 } }, delay = 0.5, duration = 0.5 }
    --     },
    --     operations =
    --     {
    --         { type = "moveHeight", height = 0, delay = 0.5, duration = 0.5 }
    --     }
    -- },
}


-- 魅惑之蝶
SkillEffectTable.skill[BattleConstants.SkillId.MEI_HUO_ZHI_DIE] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    operations =
    {
        { type = "sound", file = "skill/MeiHuoZhiDie", delay = 0.1 }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/MeiHuoZhiDie/meihuozhidie.xml",
                        res = "export/meihuozhidieBNG.shifa-hudie/shifa",
                        bind = false
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/MeiHuoZhiDie/meihuozhidie.xml",
                        res = "export/meihuozhidieBNG.shifa-di/shifa-di",
                        bind = false
                    }
                }
            }
        }
    },

    hitDelay = { 0.8, 1.0 },
    hitSequence = BattleConstants.TroopSequence.RANDOM,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/MeiHuoZhiDie/meihuozhidie.xml",
                    res = "export/meihuozhidieBNG.shouji-he/shouji",
                    bind = false
                },
            }
        }
    },
    hitActDelaySinceEffect = 0,
    hittedParams = { },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 }
    },

    autoCamera = BattleConstants.SkillCameraMoveType.CENTER
}

-- 云台神将
SkillEffectTable.skill[BattleConstants.SkillId.YUN_TAI_SHEN_JIANG] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    operations =
    {
        { type = "sound", file = "skill/YunTaiShenJiang", delay = 0 }
    },

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = - 50 }, duration = 0.2, action = false }
        },
    },

    release =
    {
        minDuration = 4.5,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/YunTaiShenJiang/yuntaishenjiang.xml",
                        res = "export/shifa/shifa",
                        delay = 0.5,
                        height = 350,
                        sortLevel = - 1
                    }
                }
            }
        },

        events =
        {
            { name = "RELEASE_HORSES", delay = 1.1 }
        },
    },

    horse =
    {
        node =
        {
            file = "Data/Art/DragonBones/battle/skill/YunTaiShenJiang/yuntaishenjiang.xml",
            attRes = "export/qibing1/qibing1",
            defRes = "export/qibing5/qibing5"
        },

        show =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/YunTaiShenJiang/yuntaishenjiang.xml",
                    res = "export/chuxian/chuxian",
                    bind = false,
                    toEnvi = false,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                    }
                }
            }
        },

        streak =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/YunTaiShenJiang/yuntaishenjiang.xml",
                    res = "export/tuowei/tuowei",
                    height = 60,
                    bind = true,
                    toEnvi = true,
                    rotate =
                    {
                        from = { pos = { x = 0, y = 0 }, height = 60 },
                        to = { pos = { x = 0, y = 1000 }, height = 80 }
                    }
                }
            }
        }
    },

    hitDelay = { 2.2, 2.5 },
    hitSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,

    hitEffects = { },
    hitActDelaySinceEffect = 0,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, params = { backDist = 20 }, proportion = 0.2 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 1 },
    },

    multiHitTotal = 8,
    multiHitDelays = { 0, 0.15, 0.3, 0.45, 0.6, 0.75, 0.9, 1.05 },
}

-- 炽火袭
SkillEffectTable.skill[BattleConstants.SkillId.ZHI_HUO_XI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    useSkillAction = true,

    moveAfterSkilling =
    {
        speed = 8000,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 300 } }, duration = 0.1, action = false }
        }
    },

    ---------------------------------------

    release =
    {
        events =
        {
            { name = "RELEASE_HORSE", delay = 0.5 }
        },
    },

    ---------------------------------------

    hitDelay = { 0.9 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects =
    {
        troop =
        {
            operations =
            {
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
            }
        }
    },
    hitActDelaySinceEffect = 0,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.8 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 5 },
        { animation = BattleConstants.DieAnimation.BACK, proportion = 1 },
    },

    multiHitTotal = 4,
    multiHitDelays = { 0, 0.15, 0.3, 0.45 },
}

-- 天生丽质
SkillEffectTable.skill[BattleConstants.SkillId.TIAN_SHENG_LI_ZHI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    operations =
    {
        { type = "sound", file = "skill/TianShengLiZhi", delay = 0 }
    },

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.2, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/TianShengLiZhi/tianshenglizhi.xml",
                        res = "export/shifa/shifa",
                        bind = true,
                        toEnvi = true,
                        defFlipX = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 2.5 }
                        }
                    }
                }
            },

            troop =
            {
                upper =
                {
                    {
                        name = "heart",
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/TianShengLiZhi/tianshenglizhi.xml",
                        res = "export/dimian/dimianxin",
                        height = BattleConfig.Troop.TROOP_HEIGHT,
                        bind = true,
                        toEnvi = false,
                        events =
                        {
                            { name = "shoot", delay = 2.2 }
                        }
                    }
                }
            }
        },

        effectsOnEnemy =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/TianShengLiZhi/tianshenglizhi.xml",
                        res = "export/aixin-fei/xin",
                        height = BattleConfig.Troop.TROOP_HEIGHT,
                        showDuration = 0.3,
                        hideDelay = 3,
                        hideDuration = 0.4,
                        bind = true,
                        toEnvi = false
                    },
                }
            }
        },
        effectsOnEnemyDelay = { 0 },
        effectsOnEnemySequence = BattleConstants.TroopSequence.SYNC,
    },

    controlMultiHitByPlayer = true,

    hittedShot =
    {
        hitDelay = { 0 },
        hitSequence = BattleConstants.TroopSequence.SYNC,

        hitEffects =
        {
            troop =
            {
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                }
            }
        },

        hitActDelaySinceEffect = 0,

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.15, params = { backDist = 10 } }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BACK, proportion = 0.5, params = { backDist = 10 } }
        },
    },

    troopHitted =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianShengLiZhi/tianshenglizhi.xml",
                res = "export/baodian/baodian",
                height = BattleConfig.Troop.TROOP_HEIGHT,
                bind = true,
                toEnvi = true
            }
        }
    },

    autoCamera = BattleConstants.SkillCameraMoveType.CENTER
}

-- 神枪突击
SkillEffectTable.skill[BattleConstants.SkillId.SHEN_QIANG_TU_JI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/ShenQiangTuJi", delay = 0 }
    },

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1 }
        },
    },

    release =
    {
        minDuration = 1.1,

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/ShenQiangTuJi/qiangbingtuji.xml",
                res = "qunqiang/qiangbingtuji",
                delay = 0.45,
                pos = { loc = 2, delta = { x = 0, y = - 80 } },
                defFlipX = true,
                defFlipY = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.55 },
                }
            }
        },
    },

    hitDelay = { 1.1, 1.2 },
    hitSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.BACK, proportion = 1 }
    }
}

-- 幼麟降世
SkillEffectTable.skill[BattleConstants.SkillId.YOU_LIN_JIANG_SHI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    useSkillAction = true,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 150 } }, duration = 0.1 }
        },
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ShenQiangTuJi/qiangbingtuji.xml",
                        res = "export/baodian/baodian",
                        delay = 1,
                        height = 60,
                        defFlipX = true,
                        defFlipY = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        }
                    }
                }
            }
        }
    },

    hitDelay = { 0.5 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 }
    },

    multiHitTotal = 6,
    multiHitDelays = { 0, 0.1, 0.2, 0.3, 0.4, 0.5 },
}

-- 刀光血影
SkillEffectTable.skill[BattleConstants.SkillId.DAO_GUANG_XUE_YING] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    operations =
    {
        { type = "sound", file = "skill/DaoGuangXueYing", delay = 0 }
    },

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.2, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DaoGuangXueYing/daoguangxueying.xml",
                        res = "export/juqi/juzi",
                        delay = 0.2,
                        bind = true,
                        toEnvi = true
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DaoGuangXueYing/daoguangxueying.xml",
                        res = "export/daoguang/daoguang",
                        delay = 0.55,
                        bind = true,
                        toEnvi = true,
                        events =
                        {
                            { name = "hitted1" }
                        },
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DaoGuangXueYing/daoguangxueying.xml",
                        res = "export/shouji1-1/shouji1-1",
                        delay = 1.3,
                        bind = false,
                        pos = { x = 0, y = 100 },
                        side = BattleConstants.Side.ATT,
                        events =
                        {
                            { name = "hitted2" }
                        },
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DaoGuangXueYing/daoguangxueying.xml",
                        res = "export/shouji1-5/shouji1-5",
                        delay = 1.3,
                        bind = false,
                        pos = { x = 0, y = - 100 },
                        side = BattleConstants.Side.DEF,
                        events =
                        {
                            { name = "hitted2" }
                        },
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        }
                    },
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DaoGuangXueYing/daoguangxueying.xml",
                        res = "export/zhenfa/zhenfa",
                        bind = true,
                        toEnvi = true
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DaoGuangXueYing/daoguangxueying.xml",
                        res = "export/dao guang xie ying png.di lie/dilie",
                        delay = 1.3,
                        bind = false,
                        pos = { x = 0, y = 100 }
                    }
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/DaoGuangXueYing/daoguangxueying.xml",
                res = "shouji-zong/shouji-zong",
                delay = 1.7,
                pos = { loc = "target", delta = { x = 0, y = 50 } },
                events =
                {
                    { name = "hitted3" }
                },
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
        },

        heroMoves =
        {
            { type = "by", pos = { x = 0, y = 120 }, delay = 0.55, duration = 0.55, action = false }
        }
    },

    controlMultiHitByPlayer = true,

    multiHitTotal = 3,

    hitted1 =
    {
        hitDelay = { 0, 0.05, 0.1 },
        hitSequence = BattleConstants.TroopSequence.LEFT_TO_RIGHT,

        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DaoGuangXueYing/daoguangxueying.xml",
                        res = "export/shouji/shouji",
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        }
                    }
                }
            }
        },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 },
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BACK, proportion = 0.5 }
        }
    },

    hitted2 =
    {
        hitDelay = { 0, 0.1 },
        hitSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 },
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 },
        }
    },

    hitted3 =
    {
        hitDelay = { 0, 0.1, 0, 0, 0.1, 0 },
        hitSequence = BattleConstants.TroopSequence.FIXED,

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 },
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 },
        }
    }
}

-- 斩将刀
SkillEffectTable.skill[BattleConstants.SkillId.ZHAN_JIANG_DAO] =
{
    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DaoGuangXueYing/daoguangxueying.xml",
                        res = "export/daoguang/daoguang",
                        delay = 0.4,
                        bind = true,
                        toEnvi = true
                    }
                }
            }
        }
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/DaoGuangXueYing/daoguangxueying.xml",
                    res = "export/shouji/shouji",
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                    }
                }
            }
        }
    },
}

-- 白衣渡江
SkillEffectTable.skill[BattleConstants.SkillId.BAI_YI_DU_JIANG] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/BaiYiDuJiang", delay = 0.4 }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "by", pos = { x = 0, y = 40 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaiYiDuJiang/baiyidujiang.xml",
                        res = "export/qishou/qishou",
                        bind = false
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaiYiDuJiang/baiyidujiang.xml",
                        res = "export/fazhen/fazhen",
                        bind = false
                    }
                }
            }
        },

        effectsOnEnemy =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaiYiDuJiang/baiyidujiang.xml",
                        res = "export/gantanhao/tanhao",
                        bind = true,
                        toEnvi = false,
                        height = 140
                    }
                }
            }
        },
        effectsOnEnemyDelay = { 1.55 },
        effectsOnEnemySequence = BattleConstants.TroopSequence.SYNC,

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/BaiYiDuJiang/baiyidujiang.xml",
                res = "export/shang/shang",
                delay = 2.75,
                pos = { loc = "target" },
                events =
                {
                    { name = "hitted1", delay = 0 },
                    { name = "hitted2", delay = 0.3 }
                },
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.3 }
                }
            },
        },

        effectsOnGround =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/BaiYiDuJiang/baiyidujiang.xml",
                res = "export/di/di",
                delay = 2.75,
                pos = { loc = "target" }
            }
        },

        events =
        {
            { name = "ship_cast", delay = 0.2 },
            { name = "hero_board", delay = 0.6 },
            { name = "ship_att", delay = 2.2 },
            { name = "hero_back", delay = 4 }
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 5 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    controlMultiHitByPlayer = true,

    multiHitTotal = 2,
    --    multiHitCritAt = 2,

    hitted1 =
    {
        hitDelay = { 0, 0.05, 0.1 },
        hitSequence = BattleConstants.TroopSequence.RIGHT_TO_LEFT,
        attackerPos = { loc = "target", delta = { x = 100, y = 0 } }
    },

    hitted2 =
    {
        hitDelay = { 0, 0.05, 0.1 },
        hitSequence = BattleConstants.TroopSequence.LEFT_TO_RIGHT,
        attackerPos = { loc = "target", delta = { x = - 100, y = 0 } }
    },

    ship =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/BaiYiDuJiang/baiyidujiang.xml",
        res = "export/chuan2/chuan2"
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 },
    },

    autoCamera = BattleConstants.SkillCameraMoveType.DISABLE
}

-- 野火燎原
SkillEffectTable.skill[BattleConstants.SkillId.YE_HUO_LIAO_YUAN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    operations =
    {
        { type = "sound", file = "skill/YeHuoLiaoYuan", delay = 0.1 }
    },

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 450 } }, duration = 0.2, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/YeHuoLiaoYuan/yehuoliaoyuan.xml",
                    res = "export/shou_li_jian1/shouji_li_jian1"
                }
            }
        }
    },

    wheel1 =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/YeHuoLiaoYuan/yehuoliaoyuan.xml",
        res = "export/shou_li_jian1/shouji_li_jian1"
    },
    wheel2 =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/YeHuoLiaoYuan/yehuoliaoyuan.xml",
        res = "export/shou_li_jian2/shouji_li_jian2"
    },

    streak =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/YeHuoLiaoYuan/yehuoliaoyuan.xml",
                res = "export/diamin_huoyan2/dimian_huoyan2",
                deltaDist = 100
            }
        }
    },

    controlMultiHitByPlayer = true,

    multiHitTotal = 2,
    --    multiHitCritAt = 2,

    hittedWheel1 =
    {
        hitEffects =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/YeHuoLiaoYuan/yehuoliaoyuan.xml",
                        res = "export/baodian 2/baodian2",
                        height = 60,
                        attFlipX = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    },
                }
            }
        },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 },
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BACK, proportion = 0.5 },
        }
    },

    hittedWheel2 =
    {
        hitEffects =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/YeHuoLiaoYuan/yehuoliaoyuan.xml",
                        res = "export/baodian 2/baodian2",
                        height = 60,
                        attFlipX = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    },
                }
            }
        },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 },
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 },
        }
    }
}

-- 八门金锁
SkillEffectTable.skill[BattleConstants.SkillId.BA_MEN_JIN_SUO] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    useSkillAction = true,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = - 50 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        minDuration = 1.9,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaMenJinSuo/baguazhen.xml",
                        res = "export/shifa/shifa",
                        bind = false
                    }
                }
            }
        },

        effectsOnGround =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/BaMenJinSuo/baguazhen.xml",
                res = "dilie/dilie",
                delay = 1.3,
                pos = { x = 0, y = 500 },
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            }
        },

        effectsOnEnemy =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaMenJinSuo/baguazhen.xml",
                        res = "export/fazhen/fazhen",
                        bind = false
                    }
                }
            }
        },
        effectsOnEnemyDelay = { 1.9, 1.5, 1.9, 1.9, 1.5, 1.9 },
        effectsOnEnemySequence = BattleConstants.TroopSequence.FIXED
    },

    hitDelay = { 1.9, 1.5, 1.9, 1.9, 1.5, 1.9 },
    hitSequence = BattleConstants.TroopSequence.FIXED,

    hittedWithSP =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaMenJinSuo/baguazhen.xml",
                    res = "export/nuqi-guang/nuqi-guang",
                    bind = false
                }
            }
        }
    },
    hittedWithStun =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaMenJinSuo/baguazhen.xml",
                    res = "export/xuanyunshi/xuanyunshi",
                    bind = false
                }
            }
        }
    },
    hittedWithHurt =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaMenJinSuo/baguazhen.xml",
                    res = "export/shanghai-jian/shanghai-jian",
                    bind = false
                }
            }
        }
    },

    hittedParams = { },
    dieParams = { },
}

-- 地裂一击
SkillEffectTable.skill[BattleConstants.SkillId.DI_LIE_YI_JI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaMenJinSuo/baguazhen.xml",
                        res = "export/shifa/shifa",
                        bind = false
                    }
                }
            }
        },

        events =
        {
            { name = "START", delay = 0.6 },
        }
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BaMenJinSuo/baguazhen.xml",
                    res = "export/fazhen/fazhen",
                    bind = false,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                    }
                }
            }
        }
    }
}

-- 霜冷长河
SkillEffectTable.skill[BattleConstants.SkillId.SHUANG_LENG_CHANG_HE] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/ShuangLengChangHe", delay = 0.1 }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ShuangLengChangHe/shuanglengchanghe.xml",
                        res = "export/shi_fa/shi_fa",
                        pos = { x = 0, y = 40 },
                        height = 90,
                        bind = false
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ShuangLengChangHe/shuanglengchanghe.xml",
                        res = "export/shi_fa2/shi_fa2",
                        delay = 0.7,
                        pos = { x = 0, y = 40 },
                        height = 90,
                        bind = false,
                        events =
                        {
                            { name = "SHOOT" }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ShuangLengChangHe/shuanglengchanghe.xml",
                        res = "export/dao_guang/dao_guang",
                        delay = 1.95,
                        bind = false,
                        events =
                        {
                            { name = "BREAK" }
                        }
                    },
                }
            }
        },

        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 100 } }, delay = 1.1, duration = 0.65, ease = "DoEaseIn", easeParams = { 2 }, action = false }
        },

        events =
        {
            { name = "BACK", delay = 2.5 }
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 0 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    controlMultiHitByPlayer = true,

    multiHitTotal = 2,
    --    multiHitCritAt = 2,

    hitted1 =
    {
        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        name = "ice",
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ShuangLengChangHe/shuanglengchanghe.xml",
                        res = "export/shou_ji1/shou_ji1",
                        stay = true,
                        bind = true,
                        toEnvi = false,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    }
                }
            }
        }
    },

    hitted2 =
    {
        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ShuangLengChangHe/shuanglengchanghe.xml",
                        res = "export/shou_ji2/shou_ji2",
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    }
                }
            }
        }
    },

    bullet =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/ShuangLengChangHe/shuanglengchanghe.xml",
        res = "export/zi_dan/zi_dan"
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.3 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.3 },
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 }
    },
}

-- 黄巾神力
SkillEffectTable.skill[BattleConstants.SkillId.HUANG_JIN_SHEN_LI] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ShuangLengChangHe/shuanglengchanghe.xml",
                        res = "export/dao_guang/dao_guang",
                        delay = 0.5,
                        bind = false
                    }
                }
            }
        }
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/ShuangLengChangHe/shuanglengchanghe.xml",
                    res = "export/shou_ji1/shou_ji1",
                    bind = true,
                    toEnvi = false,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    },
                    hideDelay = 1,
                    hideDuration = 0.5
                }
            }
        }
    },

    hittedParams = SkillEffectTable.skill[BattleConstants.SkillId.SHUANG_LENG_CHANG_HE].hittedParams,
    dieParams = SkillEffectTable.skill[BattleConstants.SkillId.SHUANG_LENG_CHANG_HE].dieParams
}

-- 雷动天地
SkillEffectTable.skill[BattleConstants.SkillId.LEI_DONG_TIAN_DI] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    operations =
    {
        { type = "sound", file = "skill/LeiDongTianDi", delay = 0 }
    },

    release =
    {
        minDuration = 2.3,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/LeiDongTianDi/leidongtiandi.xml",
                        res = "shifa/shifa",
                        pos = { x = 0, y = - 50 },
                        height = 90,
                        bind = true,
                        toEnvi = true,
                        defFlipX = true,
                        events =
                        {
                            { name = "hitted1", delay = 1.1 }
                        }
                    },
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/LeiDongTianDi/leidongtiandi.xml",
                res = "export/daoguang/daoguang",
                delay = 1.8,
                pos = { loc = "target" },
                rotate =
                {
                    from = { pos = { loc = "target", delta = { x = - 10, y = 0 } } },
                    to = { pos = { loc = "target", delta = { x = 10, y = 0 } } },
                    delta = - 10
                },
                events =
                {
                    { name = "hitted2" }
                },
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
        },

        camera =
        {
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, delay = 1.0 }
        }
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 3.1, 3.3, 3.5 },
    buffFriendActSequence = BattleConstants.TroopSequence.COLOMN_CW,

    controlMultiHitByPlayer = true,

    multiHitTotal = 2,
    --    multiHitCritAt = 2,

    autoCamera = BattleConstants.SkillCameraMoveType.DISABLE,

    hitted1 =
    {
        hitDelay = { 0, 0.1, 0.2 },
        hitSequence = BattleConstants.TroopSequence.COLOMN_CW,

        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/LeiDongTianDi/leidongtiandi.xml",
                        res = "export/shou_ji2/shou_ji2",
                        bind = false
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/LeiDongTianDi/leidongtiandi.xml",
                        res = "dilie/dilie",
                        delay = 0.15,
                        bind = false,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        }
                    }
                }
            }
        },

        hitActDelaySinceEffect = 0.2,

        attackerPos = { loc = "target" },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.8 },
        },
    },

    hitted2 =
    {
        hitDelay = { 0, 0.1, 0, 0, 0.1, 0 },
        hitSequence = BattleConstants.TroopSequence.FIXED,

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.NONE, proportion = 0.5 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
            { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 0.5 }
        },
    },
}

-- 雷动天地 剧情
SkillEffectTable.skill[BattleConstants.SkillId.LEI_DONG_TIAN_DI_STORY] = table.copy(SkillEffectTable.skill[BattleConstants.SkillId.LEI_DONG_TIAN_DI])

-- 凤凰羽衣
SkillEffectTable.skill[BattleConstants.SkillId.FENG_HUANG_YU_YI] =
{
    release =
    {
        events =
        {
            { name = "ENHANCE_BUFF" }
        }
    }
}

-- 古之恶来
SkillEffectTable.skill[BattleConstants.SkillId.GU_ZHI_E_LAI] =
{
    hitEffects = SkillEffectTable.skill[BattleConstants.SkillId.LEI_DONG_TIAN_DI].hitted1.hitEffects,
    hitActDelaySinceEffect = SkillEffectTable.skill[BattleConstants.SkillId.LEI_DONG_TIAN_DI].hitted1.hitActDelaySinceEffect,

    attackerPos = SkillEffectTable.skill[BattleConstants.SkillId.LEI_DONG_TIAN_DI].hitted1.attackerPos,

    hittedParams = SkillEffectTable.skill[BattleConstants.SkillId.LEI_DONG_TIAN_DI].hitted1.hittedParams,
    dieParams = SkillEffectTable.skill[BattleConstants.SkillId.LEI_DONG_TIAN_DI].hitted1.dieParams
}

-- 凤凰羽衣
SkillEffectTable.skill[BattleConstants.BuffCmdStatusType.SHIELDER_PHOENIX_PLUMAGE] =
{
    shielderForOther =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/others/shielder/fanghuzhao-bai.xml",
                    res = "export/fanghuzhao-bai/fanghuzhao-bai",
                    color = cc.c4f(215,37,240,255),
                    hideDelay = 0.6,
                    hideDuration = 0.2,
                    bind = true,
                    toEnvi = false
                }
            }
        }
    }
}

-- 地动山摇
SkillEffectTable.skill[BattleConstants.SkillId.DI_DONG_SHAN_YAO] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    operations =
    {
        { type = "sound", file = "skill/DiDongShanYao", delay = 0 }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml",
                        res = "export/shi_fa2/shi_fa2",
                        bind = true,
                        toEnvi = true
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml",
                        res = "export/shi_fa1/shi_fa1",
                        attFlipX = true,
                        bind = true,
                        toEnvi = false
                    }
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml",
                res = "huo/huo",
                delay = 0.9,
                pos = { loc = 11, delta = { x = - 50, y = 0 } },
                attFlipX = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml",
                res = "huo/huo",
                delay = 1.15,
                pos = { loc = 11, delta = { x = 50, y = 0 } },
                attFlipX = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml",
                res = "huo/huo",
                delay = 2,
                pos = { loc = 13, delta = { x = 0, y = 0 } },
                attFlipX = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml",
                res = "huo/huo",
                delay = 2,
                pos = { loc = 15, delta = { x = 0, y = 0 } },
                attFlipX = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml",
                res = "huo/huo",
                delay = 2.1,
                pos = { loc = 14, delta = { x = 0, y = 50 } },
                attFlipX = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
        }
    },

    hitDelay = { 0.9, 0.9, 1.15, 2, 2.1, 2 },
    hitSequence = BattleConstants.TroopSequence.FIXED,

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 2.1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams = { },
    dieParams = { }
}

-- 碎岩拳
SkillEffectTable.skill[BattleConstants.SkillId.SUI_YAN_ZHANG] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    useSkillAction = true,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 300 } }, duration = 0.1 }
        }
    },

    release =
    {
        events =
        {
            { name = "hitted", delay = 0.9 },
            { name = "hitted", delay = 1.2 },
            { name = "hitted", delay = 2.0 },
        }
    },

    controlMultiHitByPlayer = true,

    multiHitTotal = 3,

    hitted = { },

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
                    defFlipX = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                    }
                },
            }
        }
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.6, params = { backDist = 30 } }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.6 }
    }
}

-- 太乙生风
SkillEffectTable.skill[BattleConstants.SkillId.TAI_YI_SHENG_FENG] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    operations =
    {
        { type = "sound", file = "skill/TaiYiShengFeng", delay = 0 }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/TaiYiShengFeng/taiyishengfeng.xml",
                        res = "export/shi_fa/shi_fa",
                        height = 60,
                        bind = true,
                        toEnvi = true
                    }
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TaiYiShengFeng/taiyishengfeng.xml",
                res = "export/long_juan_feng/long_juan_feng",
                delay = 0.9,
                hideDelay = 1.85,
                hideDuration = 0.3,
                pos = { loc = 11, delta = { x = 150, y = - 50 } },
                moves =
                {
                    { type = "by", pos = { x = 50, y = 500 }, duration = 2.15 }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TaiYiShengFeng/taiyishengfeng.xml",
                res = "export/long_juan_feng/long_juan_feng",
                delay = 0.9 + 0.03,
                hideDelay = 1.85,
                hideDuration = 0.3,
                pos = { loc = 11, delta = { x = 50, y = - 100 } },
                moves =
                {
                    { type = "by", pos = { x = 0, y = 500 }, duration = 2.15 }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TaiYiShengFeng/taiyishengfeng.xml",
                res = "export/long_juan_feng/long_juan_feng",
                delay = 0.9 + 0.06,
                hideDelay = 1.85,
                hideDuration = 0.3,
                pos = { loc = 11, delta = { x = - 50, y = - 100 } },
                moves =
                {
                    { type = "by", pos = { x = 0, y = 500 }, duration = 2.15 }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TaiYiShengFeng/taiyishengfeng.xml",
                res = "export/long_juan_feng/long_juan_feng",
                delay = 0.9 + 0.09,
                hideDelay = 1.85,
                hideDuration = 0.3,
                pos = { loc = 11, delta = { x = - 150, y = - 50 } },
                moves =
                {
                    { type = "by", pos = { x = - 50, y = 500 }, duration = 2.15 }
                }
            },
        }
    },

    hitEffects =
    {
        troop =
        {
            operations =
            {
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.1 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.2 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.3 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.4 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.5 }
            }
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1.6, 1.65, 1.7 },
    buffFriendActSequence = BattleConstants.TroopSequence.LEFT_TO_RIGHT,

    hitDelay = { 1.06, 1.03, 1.0, 1.76, 1.73, 1.7 },
    hitSequence = BattleConstants.TroopSequence.FIXED,

    multiHitTotal = 6,
    multiHitDelays = { 0, 0.1, 0.2, 0.3, 0.4, 0.5 },

    attackerPos = { loc = "target", delta = { x = 0, y = - 100 } },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, params = { backDist = 20 }, proportion = 0.2 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 0.5 }
    }
}

-- 阴风袭
SkillEffectTable.skill[BattleConstants.SkillId.YIN_FENG_XI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    useSkillAction = true,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 200 } }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/TaiYiShengFeng/taiyishengfeng.xml",
                        res = "export/long_juan_feng/long_juan_feng",
                        delay = 0.8,
                        hideDelay = 1.85,
                        hideDuration = 0.3,
                        pos = { loc = 11, delta = { x = - 50, y = - 100 } },
                        moves =
                        {
                            { type = "by", pos = { x = 0, y = 500 }, duration = 2.15 }
                        },
                        bind = false,
                        toEnvi = true
                    }
                }

            }
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1.6 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hitDelay = { 0.8 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects = SkillEffectTable.skill[BattleConstants.SkillId.TAI_YI_SHENG_FENG].hitEffects,

    multiHitDelays = SkillEffectTable.skill[BattleConstants.SkillId.TAI_YI_SHENG_FENG].multiHitDelays,
    multiHitTotal = SkillEffectTable.skill[BattleConstants.SkillId.TAI_YI_SHENG_FENG].multiHitTotal,

    attackerPos = SkillEffectTable.skill[BattleConstants.SkillId.TAI_YI_SHENG_FENG].attackerPos,

    hittedParams = SkillEffectTable.skill[BattleConstants.SkillId.TAI_YI_SHENG_FENG].hittedParams,
    dieParams = SkillEffectTable.skill[BattleConstants.SkillId.TAI_YI_SHENG_FENG].dieParams
}

-- 雷行九天
SkillEffectTable.skill[BattleConstants.SkillId.LEI_XING_JIU_TIAN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    operations =
    {
        { type = "sound", file = "skill/leiXingJiuTian", delay = 0 }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        minDuration = 2.4,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/LeiXingJiuTian/leixingjiutian.xml",
                        res = "export/shi_fa1/shi_fa1",
                        bind = true,
                        toEnvi = true
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/LeiXingJiuTian/leixingjiutian.xml",
                        res = "export/shi_fa2/shi_fa2",
                        bind = true,
                        toEnvi = true
                    }
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/LeiXingJiuTian/leixingjiutian.xml",
                res = "export/qiu/qiu",
                delay = 1.6,
                hideDelay = 0.2,
                pos = { loc = 11, delta = { x = 0, y = 100 } },
                height = 500,
                operations =
                {
                    { type = "moveHeight", height = 0, duration = 0.2 }
                }
            },

            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/LeiXingJiuTian/leixingjiutian.xml",
                res = "export/shou_ji1/shou_ji1",
                delay = 1.8,
                pos = { loc = 11, delta = { x = 0, y = 100 } },
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.2 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.4 }
                }
            }
        },

        effectsOnGround =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/LeiXingJiuTian/leixingjiutian.xml",
                res = "export/shou_ji2/shou_ji2",
                delay = 1.8,
                pos = { loc = 11, delta = { x = 0, y = 100 } }
            }
        }
    },

    attackerPos = { loc = 11, delta = { x = 0, y = 100 } },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 2.1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hitDelay = { 1.8 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.6 },
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    }
}

-- 极光乱舞
SkillEffectTable.skill[BattleConstants.SkillId.JI_GUANG_LUAN_WU] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    useSkillAction = true,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LeiXingJiuTian/leixingjiutian.xml",
                    res = "export/qiu/qiu",
                    hideDelay = 0.2,
                    height = 500,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "moveHeight", height = 0, duration = 0.2 }
                    }
                },

                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LeiXingJiuTian/leixingjiutian.xml",
                    res = "export/shou_ji1/shou_ji1",
                    delay = 0.2,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.2 },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.4 }
                    }
                }
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LeiXingJiuTian/leixingjiutian.xml",
                    res = "export/shou_ji2/shou_ji2",
                    delay = 0.2,
                    bind = false,
                    toEnvi = true
                }
            }
        }
    },

    hitActDelaySinceEffect = 0.2,

    hitDelay = { 1.4 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.6 },
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    }
}

-- 猛虎出闸
SkillEffectTable.skill[BattleConstants.SkillId.MENG_HU_CHU_ZHA] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/MengHuChuZha", delay = 0.2 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 250 } }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/MengHuChuZha/menghuchuya.xml",
                        res = "export/dao_guang1/dao_guang1",
                        height = 80,
                        delay = 0.45,
                        pos = { x = 0, y = 150 },
                        side = BattleConstants.Side.ATT,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/MengHuChuZha/menghuchuya.xml",
                        res = "export/dao_guang2/dao_guang2",
                        height = 80,
                        delay = 0.45,
                        pos = { x = 0, y = - 150 },
                        side = BattleConstants.Side.DEF,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    }
                }
            }
        },
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1.75, 1.8, 1.85 },
    buffFriendActSequence = BattleConstants.TroopSequence.LEFT_TO_RIGHT,

    hitDelay = { 0.45 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.6 },
    },

    multiHitTotal = 5,
    multiHitDelays = { 0, 0.2, 0.7, 0.75, 0.8 },
}

-- 兽王咆哮
SkillEffectTable.skill[BattleConstants.SkillId.SHOU_WANG_PAO_XIAO] = table.copy(SkillEffectTable.skill[BattleConstants.SkillId.MENG_HU_CHU_ZHA])

SkillEffectTable.skill[BattleConstants.SkillId.SHOU_WANG_PAO_XIAO].useSkillAction = true

-- 独霸天下
SkillEffectTable.skill[BattleConstants.SkillId.DU_BA_TIAN_XIA] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    operations =
    {
        { type = "sound", file = "skill/DuBaTianXia", delay = 0.5 }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 320 } }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DuBaTianXia/dubatianxia.xml",
                        res = "export/ci1/ci",
                        delay = 0.5,
                        pos = { x = 0, y = 100 },
                        height = 60,
                        bind = true,
                        toEnvi = true,
                        defFlipX = true,
                        defFlipY = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DuBaTianXia/dubatianxia.xml",
                        res = "export/ci1/ci",
                        delay = 0.65,
                        pos = { x = 0, y = 100 },
                        height = 60,
                        bind = true,
                        toEnvi = true,
                        defFlipX = true,
                        defFlipY = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DuBaTianXia/dubatianxia.xml",
                        res = "export/ci2/ci2",
                        delay = 1.25,
                        pos = { x = 0, y = 100 },
                        height = 60,
                        bind = true,
                        toEnvi = true,
                        defFlipX = true,
                        defFlipY = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    }
                }
            }
        }
    },

    hitDelay = { 0 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.BACK, proportion = 1 },
    },

    multiHitTotal = 3,
    multiHitDelays = { 0.5, 0.65, 1.25 },
}

-- 断岳击
SkillEffectTable.skill[BattleConstants.SkillId.DUAN_YUE_JI] =
{
    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/DuBaTianXia/dubatianxia.xml",
                        res = "export/ci2/ci2",
                        delay = 0.5,
                        pos = { x = 0, y = 100 },
                        height = 60,
                        bind = true,
                        toEnvi = true,
                        defFlipX = true,
                        defFlipY = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    }
                }
            }
        }
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.BACK, proportion = 1 },
    },
}

-- 黄天震怒
SkillEffectTable.skill[BattleConstants.SkillId.HUANG_TIAN_ZHEN_NU] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    release =
    {
        minDuration = 2,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/HuangTianZhenNu/huangtianzhennu.xml",
                        res = "export/shi_fa/shi_fa",
                        pos = { x = 0, y = 50 },
                        height = 150,
                        bind = true,
                        toEnvi = true,
                    }
                }
            }
        },

        events =
        {
            { name = "TRANSFER_ATT", delay = 0.1 },
            { name = "ATTACK", delay = 0.8 }
        },

        camera =
        {
            { type = "focus", to = cc.pMul(BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, - 1), scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, delay = 0 },
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, delay = 0.75 }
        }
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    hitDelay = { 0, 0.2, 0.4 },
    hitSequence = BattleConstants.TroopSequence.COLOMN_CW,

    attackerPos = { loc = "target" },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    },

    controlMultiHitByPlayer = true,
    multiHitInfo =
    {
        [1] =
        {
            multiHitTotal = 6,
            multiHitDelays = { 0, 0.3, 0.6, 0.9, 1.2, 1.5 }
        },
        [2] =
        {
            multiHitTotal = 3,
            multiHitDelays = { 0, 0.3, 0.6 }
        },
        [3] =
        {
            multiHitTotal = 2,
            multiHitDelays = { 0, 0.3 }
        },
    },

    attTransferedEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/HuangTianZhenNu/huangtianzhennu.xml",
                    res = "export/fu/fu",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = true,
                    toEnvi = true
                }
            }
        }
    },

    multiHitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/HuangTianZhenNu/huangtianzhennu.xml",
                    res = "export/shou_ji/shou_ji",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = false,
                    toEnvi = false,
                    pos = { x = { - 50, 50 }, y = { - 50, 50 } },
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                        { type = "sound", file = "skill/HuangTianZhengNu" }
                    }
                }
            }
        }
    },

    autoCamera = BattleConstants.SkillCameraMoveType.DISABLE
}

-- 太平神术
SkillEffectTable.skill[BattleConstants.SkillId.TAI_PING_SHEN_SHU] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    useSkillAction = true,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/HuangTianZhenNu/huangtianzhennu.xml",
                    res = "export/shou_ji/shou_ji",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = false,
                    toEnvi = false,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                }
            }
        }
    },

    hitDelay = { 0.9 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    attackerPos = SkillEffectTable.skill[BattleConstants.SkillId.HUANG_TIAN_ZHEN_NU].attackerPos,

    hittedParams = SkillEffectTable.skill[BattleConstants.SkillId.HUANG_TIAN_ZHEN_NU].hittedParams,
    dieParams = SkillEffectTable.skill[BattleConstants.SkillId.HUANG_TIAN_ZHEN_NU].dieParams
}

-- 神龙在天
SkillEffectTable.skill[BattleConstants.SkillId.SHEN_LONG_ZAI_TIAN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/ShenLongZaiTian", delay = 0 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ShenLongZaiTian/shenlongzaitian.xml",
                        res = "export/xu_li2-S/renqian",
                        defFlipX = true,
                        bind = false,
                        toEnvi = false
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ShenLongZaiTian/shenlongzaitian.xml",
                        res = "export/xu_li1-S/renhou",
                        defFlipX = true,
                        bind = false,
                        toEnvi = false
                    }
                }
            }
        },

        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 200 } }, delay = 0.5, duration = 0.45, jump = 400, action = false }
        },

        events =
        {
            { name = "hitted1", delay = 0.95 },
            { name = "hitted2", delay = 1.35 },
            { name = "hitted3", delay = 2.3 },
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 2.5 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    controlMultiHitByPlayer = true,

    multiHitTotal = 3,

    hitted1 =
    {
        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ShenLongZaiTian/shenlongzaitian.xml",
                        res = "export/bao_dian/bao_dian",
                        height = BattleConfig.Troop.TROOP_HEIGHT,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        }
                    }
                }
            }
        },
    },

    hitted2 =
    {
        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ShenLongZaiTian/shenlongzaitian.xml",
                        res = "export/bao_dian/bao_dian",
                        height = BattleConfig.Troop.TROOP_HEIGHT,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        }
                    }
                }
            }
        },
    },

    hitted3 =
    {
        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ShenLongZaiTian/shenlongzaitian.xml",
                        res = "export/daoguang5/di_lie5",
                        side = BattleConstants.Side.ATT,
                        bind = false,
                        toEnvi = true
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ShenLongZaiTian/shenlongzaitian.xml",
                        res = "export/daoguang1/di_lie1",
                        side = BattleConstants.Side.DEF,
                        bind = false,
                        toEnvi = true
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ShenLongZaiTian/shenlongzaitian.xml",
                        res = "export/dilie/dilie",
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                        }
                    }
                }
            }
        },

        hitDelay = { 0.05 },
        hitSequence = BattleConstants.TroopSequence.SYNC,
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.6 },
    }
}

-- 龙战于野
SkillEffectTable.skill[BattleConstants.SkillId.LONG_ZHAN_YU_YE] =
{
    hitEffects = SkillEffectTable.skill[BattleConstants.SkillId.SHEN_LONG_ZAI_TIAN].hitted3.hitEffects,

    hittedParams = SkillEffectTable.skill[BattleConstants.SkillId.SHEN_LONG_ZAI_TIAN].hittedParams,
    dieParams = SkillEffectTable.skill[BattleConstants.SkillId.SHEN_LONG_ZAI_TIAN].dieParams
}

-- 星火燎原
SkillEffectTable.skill[BattleConstants.SkillId.XING_HUO_LIAO_YUAN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    operations =
    {
        { type = "sound", file = "skill/XingHuoLiaoYuan", delay = 0 }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = - 50 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        minDuration = 3.1,

        effectsOnMe =
        {
            hero =
            {
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/XingHuoLiaoYuan/xinghuoliaoyuan.xml",
                        res = "export/PNG.shi_fa/png.shi_fa",
                        pos = { x = 0, y = 70 },
                        height = 110,
                        bind = true,
                        toEnvi = false,
                        side = BattleConstants.Side.ATT
                    },
                },
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/XingHuoLiaoYuan/xinghuoliaoyuan.xml",
                        res = "export/PNG.shi_fa5/png.shi_fa5",
                        pos = { x = 0, y = - 70 },
                        height = 110,
                        bind = true,
                        toEnvi = false,
                        side = BattleConstants.Side.DEF
                    }
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/XingHuoLiaoYuan/xinghuoliaoyuan.xml",
                res = "export/PNG.shou_ji/png.shou_ji",
                delay = 2.5,
                pos = { loc = 11, delta = { x = 0, y = 150 } },
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.05 }
                }
            }
        }
    },

    hitDelay = { 2.5 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    attackerPos = { loc = 11, delta = { x = 0, y = 100 } },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 },
    }
}

-- 天火降临
SkillEffectTable.skill[BattleConstants.SkillId.TIAN_HUO_JIANG_LIN] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    useSkillAction = true,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/XingHuoLiaoYuan/xinghuoliaoyuan.xml",
                    res = "export/PNG.shou_ji/png.shou_ji",
                    delay = 1,
                    scale = 0.8,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.05 }
                    }
                }
            },
            lower =
            {
                {
                    type = "action",
                    file = "Data/Art/Action/battle/other.action",
                    res = "target_focus",
                    bind = false,
                    toEnvi = true
                }
            }
        }
    },
    hitActDelaySinceEffect = 1,

    hitDelay = { 0.7 },
    hitSequence = BattleConstants.TroopSequence.SYNC,



    hittedParams = SkillEffectTable.skill[BattleConstants.SkillId.XING_HUO_LIAO_YUAN].hittedParams,
    dieParams = SkillEffectTable.skill[BattleConstants.SkillId.XING_HUO_LIAO_YUAN].dieParams
}

-- 赤地千里
SkillEffectTable.skill[BattleConstants.SkillId.CHI_DI_QIAN_LI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/ChiDiQianLi", delay = 0.6 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = - 50 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ChiDiQianLi/chiditianli.xml",
                        res = "export/shi_fa/shi_fa",
                        delay = 0.35,
                        pos = { x = 0, y = 60 },
                        height = 190,
                        bind = true,
                        toEnvi = true,
                        defFlipX = true
                    }
                }
            }
        },
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/ChiDiQianLi/chiditianli.xml",
                    res = "shouji/shouji",
                    bind = false,
                    toEnvi = true
                }
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/ChiDiQianLi/chiditianli.xml",
                    res = "shouji2/shouji2",
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.13 },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.2 },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.27 },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.33 },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.4 },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.53 },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.6 }
                    }
                }
            }
        }
    },

    hitDelay = { 1.9 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    attackerPos = { loc = "target" },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 1 }
    },

    multiHitTotal = 7,
    multiHitDelays = { 0.13, 0.2, 0.27, 0.33, 0.4, 0.53, 0.6 }
}

-- 海啸风卷
SkillEffectTable.skill[BattleConstants.SkillId.HAI_XIAO_FENG_JUAN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/HaiXiaoFengJuan", delay = 0.25 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = - 50 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/HaiXiaoFengJuan/haixiaofengjuan.xml",
                        res = "export/shi_fa1/shi_fa1",
                        bind = true,
                        toEnvi = false
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/HaiXiaoFengJuan/haixiaofengjuan.xml",
                        res = "export/shi_fa2/shi_fa2",
                        bind = true,
                        toEnvi = false
                    }
                }
            }
        },

        events =
        {
            { name = "CREATE_VORTEXES", delay = 0.6 },
            { name = "hitted", delay = 0.7 + 0.0 },
            { name = "hitted", delay = 0.7 + 0.05 },
            { name = "hitted", delay = 0.7 + 0.15 },
            { name = "hitted", delay = 0.7 + 0.25 },
            { name = "hitted", delay = 0.7 + 0.3 },
            { name = "hitted", delay = 0.7 + 0.35 },
            { name = "hitted", delay = 0.7 + 0.4 },
            { name = "hitted", delay = 0.7 + 0.45 }
        }
    },

    vortex =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/HaiXiaoFengJuan/haixiaofengjuan.xml",
        res = "export/shouji/shouji",
        vortexParams =
        {
            velocity = 2 * math.pi,
            radius = 40,
            altitude = 800,
            avatatInProbability = 0.3,
            seek = 3000,
            gravity = 2000,
            duration = 1.4
        }
    },

    controlMultiHitByPlayer = true,

    multiHitTotal = 8,

    hitDelay = { 0, 0.1, 0.2 },
    hitSequence = BattleConstants.TroopSequence.LEFT_TO_RIGHT,

    hitted = { }
}

SkillEffectTable.skill[BattleConstants.SkillId.HAI_XIAO_FENG_JUAN1] = SkillEffectTable.skill[BattleConstants.SkillId.HAI_XIAO_FENG_JUAN]

-- 水流破
SkillEffectTable.skill[BattleConstants.SkillId.SHUI_LIU_PO] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.HAI_XIAO_FENG_JUAN])

SkillEffectTable.skill[BattleConstants.SkillId.SHUI_LIU_PO].releaseType = BattleConstants.SkillReleaseType.IN_PLACE
SkillEffectTable.skill[BattleConstants.SkillId.SHUI_LIU_PO].useSkillAction = true

SkillEffectTable.skill[BattleConstants.SkillId.SHUI_LIU_PO].operations = nil

SkillEffectTable.skill[BattleConstants.SkillId.SHUI_LIU_PO].prepare = nil

--水流破暗金
SkillEffectTable.skill[BattleConstants.SkillId.SHUI_LIU_PO1] = SkillEffectTable.skill[BattleConstants.SkillId.SHUI_LIU_PO]

-- 天地同寿
SkillEffectTable.skill[BattleConstants.SkillId.TIAN_DI_TONG_SHOU] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    release =
    {
        minDuration = 2
    },

    operations =
    {
        { type = "sound", file = "skill/TianDiTongShou", delay = 0.5 }
    },

    ---------------------------------------

    cast =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianDiTongShou/tianditongshou.xml",
                res = "export/xu_li/xu_li",
                bind = false,
                toEnvi = false
            }
        }
    },

    run =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianDiTongShou/tianditongshou.xml",
                res = "export/skill1/skill1",
                bind = true,
                toEnvi = false,
                side = BattleConstants.Side.ATT
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianDiTongShou/tianditongshou.xml",
                res = "export/skill5/skill5",
                bind = true,
                toEnvi = false,
                side = BattleConstants.Side.DEF
            }
        }
    },

    arrive =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianDiTongShou/tianditongshou.xml",
                res = "export/bao_dian/bao_dian",
                height = 60,
                bind = false,
                toEnvi = false
            }
        }
    },

    explosive =
    {
        type = "action",
        file = "Data/Art/Action/battle/other.action",
        res = "explosive"
    },
    leadingWire =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/TianDiTongShou/tianditongshou.xml",
        res = "export/huo_xin/huo_xin",
        height = 60
    },
    explosion =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/TianDiTongShou/tianditongshou.xml",
        res = "export/bao_zha/bao_zha"
    },

    ---------------------------------------

    leaveExplosivePos = { loc = "target", delta = { x = 0, y = - 250 } },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    },
}

-- 霹雳弹
SkillEffectTable.skill[BattleConstants.SkillId.PI_LI_DAN] = table.copy(SkillEffectTable.skill[BattleConstants.SkillId.TIAN_DI_TONG_SHOU])

SkillEffectTable.skill[BattleConstants.SkillId.PI_LI_DAN].useSkillAction = true

-- 青龙摆尾
SkillEffectTable.skill[BattleConstants.SkillId.QING_LONG_BAI_WEI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/QingLongBaiWei", delay = 0.8 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    rotateRadius = 250,
    rotateDuration = 1.5,

    rotate =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/QingLongBaiWei/qinglongbaiwei.xml",
        res = "export/daoguang_kaishi/daoguang",
        height = 45
    },

    ---------------------------------------

    release =
    {
        minDuration = 3.2
    },

    ---------------------------------------

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QingLongBaiWei/qinglongbaiwei.xml",
                    res = "export/shouji/shouji",
                    pos = { x = 50, y = 50 },
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    delay = 0,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK },
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QingLongBaiWei/qinglongbaiwei.xml",
                    res = "export/shouji/shouji",
                    pos = { x = - 50, y = 0 },
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    delay = 0.15,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QingLongBaiWei/qinglongbaiwei.xml",
                    res = "export/shouji/shouji",
                    pos = { x = 0, y = - 50 },
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    delay = 0.3,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK }
                    }
                }
            }
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 2.8, 2.9, 3 },
    buffFriendActSequence = BattleConstants.TroopSequence.COLOMN_CCW,

    hitDelay = { 1.2, 0.1, 0.3, 1.0, 0.7, 0.5 },
    hitSequence = BattleConstants.TroopSequence.FIXED,

    attackerPos = { loc = "target" },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    },

    ---------------------------------------

    multiHitTotal = 3,
    multiHitDelays = { 0, 0.15, 0.3 },
}

-- 双龙出海
SkillEffectTable.skill[BattleConstants.SkillId.SHUANG_LONG_CHU_HAI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    useSkillAction = true,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 150 } }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/QingLongBaiWei/qinglongbaiwei.xml",
                        res = "export/daoguang_kaishi/daoguang",
                        height = 45,
                        bind = true,
                        toEnvi = true,
                        delay = 0.7,
                        showDuration = 0.1,
                        hideDelay = 1.55,
                        hideDuration = 0.2
                    }
                }
            }
        }
    },

    hitDelay = { 0.7 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QingLongBaiWei/qinglongbaiwei.xml",
                    res = "export/shouji/shouji",
                    pos = { x = 50, y = 40 },
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    delay = 0.1,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK },
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QingLongBaiWei/qinglongbaiwei.xml",
                    res = "export/shouji/shouji",
                    pos = { x = - 50, y = 0 },
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    delay = 0.3,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QingLongBaiWei/qinglongbaiwei.xml",
                    res = "export/shouji/shouji",
                    pos = { x = - 30, y = 40 },
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    delay = 0.5,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QingLongBaiWei/qinglongbaiwei.xml",
                    res = "export/shouji/shouji",
                    pos = { x = 0, y = 50 },
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    delay = 0.7,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QingLongBaiWei/qinglongbaiwei.xml",
                    res = "export/shouji/shouji",
                    pos = { x = - 40, y = - 10 },
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    delay = 0.9,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QingLongBaiWei/qinglongbaiwei.xml",
                    res = "export/shouji/shouji",
                    pos = { x = 30, y = 30 },
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    delay = 1.1,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QingLongBaiWei/qinglongbaiwei.xml",
                    res = "export/shouji/shouji",
                    pos = { x = 0, y = - 50 },
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    delay = 1.3,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK },
                    }
                }
            }
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1.5 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    },

    multiHitTotal = 7,
    multiHitDelays = { 0.1, 0.3, 0.5, 0.7, 0.9, 1.1, 1.3 },
}

-- 火箭轰击
SkillEffectTable.skill[BattleConstants.SkillId.HUO_JIAN_HONG_JI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },
    operations =
    {
        { type = "sound", file = "skill/HuoJianHongJi", delay = 0 }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", y = - 100 }, duration = 0.1, action = false }
        }
    },

    ---------------------------------------

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/HuoJianHongJi/huojianhongji0.xml",
                        res = "export/jian/jian",
                        pos = { x = 0, y = 150 },
                        rotate =
                        {
                            from = { pos = { x = 0, y = 150 }, height = 60 },
                            to = { pos = { x = 0, y = 250 }, height = 60 }
                        },
                        height = 60,
                        bind = false,
                        toEnvi = true,
                        delay = 0.1,
                        events =
                        {
                            { name = "hitted", delay = 0.1 }
                        },
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/HuoJianHongJi/huojianhongji0.xml",
                        res = "export/jian/jian",
                        pos = { x = - 30, y = 150 },
                        rotate =
                        {
                            from = { pos = { x = - 30, y = 150 }, height = 60 },
                            to = { pos = { x = - 50, y = 250 }, height = 60 }
                        },
                        height = 60,
                        bind = false,
                        toEnvi = true,
                        delay = 0.35,
                        events =
                        {
                            { name = "hitted", delay = 0.1 },
                        },
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/HuoJianHongJi/huojianhongji0.xml",
                        res = "export/jian/jian",
                        pos = { x = 30, y = 150 },
                        rotate =
                        {
                            from = { pos = { x = 30, y = 150 }, height = 60 },
                            to = { pos = { x = 50, y = 250 }, height = 60 }
                        },
                        height = 60,
                        bind = false,
                        toEnvi = true,
                        delay = 0.8,
                        events =
                        {
                            { name = "hitted", delay = 0.1 },
                        },
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/HuoJianHongJi/huojianhongji1.xml",
                        res = "export/bao_fa1/bao_fa1",
                        pos = { x = 0, y = 70 },
                        height = 180,
                        defFlipX = true,
                        bind = false,
                        toEnvi = true,
                        delay = 1.0
                    }
                }
            }
        },

        events =
        {
            { name = "hittedUltimate", delay = 2.3 },
        }
    },

    ---------------------------------------

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 2 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    controlMultiHitByPlayer = true,

    multiHitTotal = 4,
    --    multiHitCritAt = 4,

    hitEffects =
    {
        troop =
        {
            operations =
            {
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
            }
        }
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.5 }
    },

    hitted = { },

    hittedUltimate =
    {
        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/HuoJianHongJi/huojianhongji0.xml",
                        res = "export/shou_ji/shou_ji",
                        height = BattleConfig.Troop.TROOP_HEIGHT,
                        attFlipX = true,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                        }
                    }
                }
            }
        },

        attackerPos = { loc = "target" },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 },
        },

        hitDelay = { 0.2 },
        hitSequence = BattleConstants.TroopSequence.SYNC,

        hitActDelaySinceEffect = 0.2
    },
}

-- 刑日箭牢
SkillEffectTable.skill[BattleConstants.SkillId.XING_RI_JIAN_LAO] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },
    operations =
    {
        { type = "sound", file = "skill/HouYiSheRi", delay = 0 }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", y = - 100 }, duration = 0.1, action = false }
        }
    },

    ---------------------------------------

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/XingRiJianLao/XingRiJianLao_shifa.xml",
                        res = "shifa/shifa",
                        pos = { x = 0, y = 0 },
                        rotate =
                        {
                            from = { pos = { x = 0, y = 150 }, height = 60 },
                            to = { pos = { x = 0, y = 250 }, height = 60 }
                        },
                        height = 60,
                        bind = false,
                        toEnvi = true,
                        scale = 2.0,
                        delay = 0.46,
                        events =
                        {
                            { name = "hitted", delay = 0.5 }
                        },
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/XingRiJianLao/XingRiJianLao_shifa.xml",
                        res = "shifa/shifa",
                        pos = { x = 0, y = 0 },
                        rotate =
                        {
                            from = { pos = { x = -30, y = 150 }, height = 60 },
                            to = { pos = { x = -80, y = 250 }, height = 60 }
                        },
                        height = 60,
                        bind = false,
                        toEnvi = true,
                        scale = 2.0,
                        delay = 1.36,
                        -- events =
                        -- {
                        --     { name = "hitted", delay = 0.5 }
                        -- },
                    },
                }
            }
        },

        events =
        {
            { name = "hittedUltimate", delay = 1.5 },
        }
    },

    ---------------------------------------

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 2 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    controlMultiHitByPlayer = true,

    multiHitTotal = 2,
    --    multiHitCritAt = 4,

    hitEffects =
    {
        troop =
        {
            operations =
            {
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
            }
        }
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.5 }
    },

    hitted = { },

    hittedUltimate =
    {
        hitEffects =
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
                        delay = 0.1,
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
                        delay = 0.2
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
                        delay = 0.3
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
                        delay = 0.4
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
                        delay = 0.5
                    }
                }
            }
        },

        attackerPos = { loc = "target" },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 },
        },

        hitDelay = { 0.2 },
        hitSequence = BattleConstants.TroopSequence.SYNC,

        hitActDelaySinceEffect = 0.8
    },
}

-- 千疮百孔
SkillEffectTable.skill[BattleConstants.SkillId.QIAN_CHUANG_BAI_LONG] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    operations =
    {
        { type = "sound", file = "skill/QianChuangBaiKong", delay = 0 }
    },

    ---------------------------------------

    release =
    {
        minDuration = 3.2,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/QianChuangBaiKong/qiancangbaikong.xml",
                        res = "export/shouji/shifa",
                        bind = true,
                        toEnvi = false
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/QianChuangBaiKong/qiancangbaikong.xml",
                        res = "jianqun/jianqun",
                        delay = 0.78,
                        bind = false,
                        toEnvi = true,
                        defFlipX = true
                    }
                },
            }
        },

        camera =
        {
            { type = "focus", to = "hero", scale = 1.15, screenOffsetRatio = { x = - 0.1, y = - 0.2 }, hideTerrain = true },
            { type = "focus", to = "enemy", scale = 1.15, delay = 1.75, screenOffsetRatio = { x = 0.1, y = - 0.2 }, hideTerrain = true }
        }
    },

    finish =
    {
        operations =
        {
            { type = "unfocus" }
        }
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QianChuangBaiKong/qiancangbaikong.xml",
                    res = "export/biaoqiang/qiang",
                    bind = false,
                    toEnvi = true
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QianChuangBaiKong/qiancangbaikong.xml",
                    res = "export/qiancangbaikong.baozha0/shouji",
                    delay = 0.15,
                    bind = false,
                    toEnvi = true,
                    attFlipX = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0 },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.2 },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.4 },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.6 },
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.8 }
                    }
                },
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QianChuangBaiKong/qiancangbaikong.xml",
                    res = "export/shoujidi/shoujidi",
                    delay = 0.15,
                    bind = false,
                    toEnvi = true
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QianChuangBaiKong/qiancangbaikong.xml",
                    res = "export/shouji/shouji",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    delay = 0.15,
                    bind = false,
                    toEnvi = true
                }
            }
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 3 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hitDelay = { 2.0 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    attackerPos = { loc = "target" },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 1 },
    },

    multiHitTotal = 11,
    multiHitDelays = { 0.15, 0.25, 0.35, 0.35, 0.45, 0.55, 0.65, 0.75, 0.85, 0.95, 1.05 },

    autoCamera = BattleConstants.SkillCameraMoveType.DISABLE
}

-- 闭月羞花
SkillEffectTable.skill[BattleConstants.SkillId.BI_YUE_XIU_HUA] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    operations =
    {
        { type = "sound", file = "skill/QianChuangBaiKong", delay = 0 }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = - 100 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnFriend =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BiYueXiuHua/biyuexiuhua.xml",
                        res = "export/shi_fa/shi_fa",
                        bind = true,
                        toEnvi = true
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BiYueXiuHua/biyuexiuhua.xml",
                        res = "export/buff/buff",
                        delay = 1.55,
                        bind = true,
                        toEnvi = true
                    }
                }
            }
        },

        effectsOnFriendDelay = { 0 },
        effectsOnFriendSequence = BattleConstants.TroopSequence.SYNC,
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1.8 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    ---------------------------------------

    hitDelay = { 0.9, 1.1 },
    hitSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/BiYueXiuHua/biyuexiuhua.xml",
                    res = "export/shou_ji/shou_ji",
                    bind = true,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                    }
                }
            }
        }
    },
    hitActDelaySinceEffect = 0.1,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 1 }
    }
}

-- 花弄月
SkillEffectTable.skill[BattleConstants.SkillId.HUA_NONG_YUE] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.BI_YUE_XIU_HUA])

SkillEffectTable.skill[BattleConstants.SkillId.HUA_NONG_YUE].releaseType = BattleConstants.SkillReleaseType.IN_PLACE
SkillEffectTable.skill[BattleConstants.SkillId.HUA_NONG_YUE].useSkillAction = true

SkillEffectTable.skill[BattleConstants.SkillId.HUA_NONG_YUE].operations = nil

SkillEffectTable.skill[BattleConstants.SkillId.HUA_NONG_YUE].prepare = { }

-- 仁义无双
SkillEffectTable.skill[BattleConstants.SkillId.REN_YI_WU_SHUANG] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },
    operations =
    {
        { type = "sound", file = "skill/RenYiWuShuang", delay = 0 }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
        }
    },


    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/RenYiWuShuang/renyiwushuang.xml",
                        res = "export/shifa/shifa",
                        height = 250,
                        bind = true,
                        toEnvi = true
                    }
                }
            }
        },

        effectsOnFriend =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/RenYiWuShuang/renyiwushuang.xml",
                        res = "export/buff1/xuli1",
                        bind = true,
                        toEnvi = false
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/RenYiWuShuang/renyiwushuang.xml",
                        res = "export/buff0/xuli2",
                        bind = true,
                        toEnvi = false
                    }
                }
            }
        },
        effectsOnFriendDelay = { 2.5 },
        effectsOnFriendSequence = BattleConstants.TroopSequence.SYNC,

        camera =
        {
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, delay = 1.2 },
            { type = "unfocus", delay = 2.5 }
        }
    },

    hitDelay = { 1.4 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/RenYiWuShuang/renyiwushuang.xml",
                    res = "export/shouji/shouji",
                    bind = true,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                    }
                }
            }
        }
    },
    hitActDelaySinceEffect = 0.05,

    attackerPos = { loc = "target" },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 2.8 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    autoCamera = BattleConstants.SkillCameraMoveType.DISABLE
}

-- 桃园结义
SkillEffectTable.skill[BattleConstants.SkillId.TAO_YUAN_JIE_YI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    useSkillAction = true,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 300 } }, duration = 0.1, action = false }
        }
    },

    hitDelay = SkillEffectTable.skill[BattleConstants.SkillId.REN_YI_WU_SHUANG].hitDelay,
    hitSequence = SkillEffectTable.skill[BattleConstants.SkillId.REN_YI_WU_SHUANG].hitSequence,

    hitEffects = SkillEffectTable.skill[BattleConstants.SkillId.REN_YI_WU_SHUANG].hitEffects,
    hitActDelaySinceEffect = SkillEffectTable.skill[BattleConstants.SkillId.REN_YI_WU_SHUANG].hitActDelaySinceEffect,

    attackerPos = SkillEffectTable.skill[BattleConstants.SkillId.REN_YI_WU_SHUANG].attackerPos,

    hittedParams = SkillEffectTable.skill[BattleConstants.SkillId.REN_YI_WU_SHUANG].hittedParams,
    dieParams = SkillEffectTable.skill[BattleConstants.SkillId.REN_YI_WU_SHUANG].dieParams,
}

-- 止戈兴仁
SkillEffectTable.skill[BattleConstants.SkillId.ZHI_GE_XING_REN] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    useSkillAction = true,

    ---------------------------------------

    release =
    {
        events =
        {
            { name = "SWORDS_ATTACK", delay = 1 },
            { name = "HERO_ATTACK", delay = 1.4 }
        },
    },

    hittedBySword =
    {
        hitEffects = { },

        hittedParams = { },
        dieParams = { },
    },

    hittedByHero =
    {
        hitEffects = SkillEffectTable.skill[BattleConstants.SkillId.REN_YI_WU_SHUANG].hitEffects,

        attackerPos = SkillEffectTable.skill[BattleConstants.SkillId.REN_YI_WU_SHUANG].attackerPos,

        hittedParams = SkillEffectTable.skill[BattleConstants.SkillId.REN_YI_WU_SHUANG].hittedParams,
        dieParams = SkillEffectTable.skill[BattleConstants.SkillId.REN_YI_WU_SHUANG].dieParams,
    },

    controlMultiHitByPlayer = true,

    multiHitTotal = 1,
}

-- 仁者无敌
SkillEffectTable.skill[BattleConstants.SkillId.REN_ZHE_WU_DI] =
{
    shielder =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/others/shielder/fanghuzhao-bai.xml",
                    res = "export/fanghuzhao-bai/fanghuzhao-bai",
                    color = cc.c4f(255,204,128,255),
                    hideDelay = 0.6,
                    hideDuration = 0.2,
                    bind = true,
                    toEnvi = false
                }
            }
        }
    }
}

-- 逆我者死
SkillEffectTable.skill[BattleConstants.SkillId.NI_WO_ZHE_SI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },
    operations =
    {
        { type = "sound", file = "skill/NiWoZheSi", delay = 0 }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = - 100 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/NiWoZheSi/niwozhesi.xml",
                        res = "export/shifa/shifa",
                        bind = true,
                        toEnvi = true
                    }
                }
            }
        },

        events =
        {
            { name = "ATTACK_MAIN_TARGET", delay = 1 },
            { name = "ATTACK_SUB_TARGETS", delay = 1.4 }
        }
    },

    hittedMainTarget =
    {
        attackerPos = { loc = "target" },

        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/NiWoZheSi/niwozhesi.xml",
                        res = "export/shouji/shouji",
                        scale = 0.7,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.15 }
                        }
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/NiWoZheSi/niwozhesi.xml",
                        res = "export/shouji-di/shouji-di",
                        scale = 0.7,
                        bind = false,
                        toEnvi = true
                    }
                }
            }
        },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 },
        },

        multiHitTotal = 4,
        multiHitDelays = { 0.1, 0.2, 0.3, 0.4 }
    },

    hittedSubTarget =
    {
        attackerPos = { loc = "target" },

        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/NiWoZheSi/niwozhesi.xml",
                        res = "export/shouji/shouji",
                        scale = 0.7,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.15 }
                        }
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/NiWoZheSi/niwozhesi.xml",
                        res = "export/shouji-di/shouji-di",
                        scale = 0.7,
                        bind = false,
                        toEnvi = true
                    }
                }
            }
        },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 },
        },

        multiHitTotal = 4,
        multiHitDelays = { 0.1, 0.2, 0.3, 0.4 }
    },

    controlMultiHitByPlayer = true
}

-- 霸王
SkillEffectTable.skill[BattleConstants.SkillId.BA_WANG] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    useSkillAction = true,

    hitDelay = { 1 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/NiWoZheSi/niwozhesi.xml",
                    res = "export/shouji/shouji",
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.15 }
                    }
                }
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/NiWoZheSi/niwozhesi.xml",
                    res = "export/shouji-di/shouji-di",
                    bind = false,
                    toEnvi = true
                }
            }
        }
    },

    attackerPos = { loc = "target" },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 },
    },

    multiHitTotal = 4,
    multiHitDelays = { 0.1, 0.2, 0.3, 0.4 }
}

-- 绝仁
SkillEffectTable.skill[BattleConstants.SkillId.JUE_REN] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.BA_WANG])
SkillEffectTable.skill[BattleConstants.SkillId.JUE_REN].useSkillAction = false
SkillEffectTable.skill[BattleConstants.SkillId.JUE_REN].useSkillAction = true

-- 锦帆天下
SkillEffectTable.skill[BattleConstants.SkillId.JIN_FAN_TIAN_XIA] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/JingFanTianXia", delay = 0 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 240 } }, duration = 0.1, action = false }
        },
    },

    release =
    {
        minDuration = 3.4,

        events =
        {
            { name = "hitted1", delay = 0.4 },
            { name = "hitted1", delay = 1.1 },
            { name = "hitted1", delay = 1.4 }
        },

        operations =
        {
            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.4 },
            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 1.1 },
            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 1.4 }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/JinFanTianXia/jinfantianxia.xml",
                res = "export/chuan1/chuan",
                delay = 2.2,
                pos = { loc = "target", delta = { x = 0, y = - 500 } },
                moves =
                {
                    { type = "by", pos = { x = 0, y = 400 }, duration = 0.65 }
                },
                events =
                {
                    { name = "hitted2", delay = 0.4 }
                },
                side = BattleConstants.Side.ATT,
                hideDelay = 0.6,
                hideDuration = 0.25
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/JinFanTianXia/jinfantianxia.xml",
                res = "chuan5/chuan",
                delay = 2.2,
                pos = { loc = "target", delta = { x = 0, y = 500 } },
                moves =
                {
                    { type = "by", pos = { x = 0, y = - 400 }, duration = 0.65 }
                },
                events =
                {
                    { name = "hitted2", delay = 0.4 }
                },
                side = BattleConstants.Side.DEF,
                hideDelay = 0.6,
                hideDuration = 0.25
            },
        },

        effectsOnEnemy =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/JinFanTianXia/jinfantianxia.xml",
                        res = "export/baodian1/baodian1",
                        bind = true,
                        toEnvi = true
                    }
                }
            }
        },
        effectsOnEnemyDelay = { 0.4 },
        effectsOnEnemySequence = BattleConstants.TroopSequence.SYNC,
    },

    controlMultiHitByPlayer = true,

    multiHitTotal = 4,

    hitted1 =
    {
        hitEffects =
        {
            troop =
            {
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                }
            }
        },
    },

    hitted2 =
    {
        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/JinFanTianXia/jinfantianxia.xml",
                        res = "export/shui_baodian5/shui_baodian5",
                        side = BattleConstants.Side.ATT,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.2 }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/JinFanTianXia/jinfantianxia.xml",
                        res = "export/shui_baodian1/shui_baodian1",
                        side = BattleConstants.Side.DEF,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.2 }
                        }
                    },
                }
            }
        },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.FLY, params = { backDist = 150, height = 75 }, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
        },
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 1 }
    }
}

-- 轻舟突袭
SkillEffectTable.skill[BattleConstants.SkillId.QIN_ZHOU_TU_XI] =
{
    release =
    {
        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/JinFanTianXia/jinfantianxia.xml",
                res = "export/chuan1/chuan",
                delay = 0.4,
                pos = { loc = "target", delta = { x = 0, y = - 350 } },
                moves =
                {
                    { type = "by", pos = { x = 0, y = 400 }, duration = 0.65 }
                },
                side = BattleConstants.Side.ATT,
                hideDelay = 0.6,
                hideDuration = 0.25
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/JinFanTianXia/jinfantianxia.xml",
                res = "chuan5/chuan",
                delay = 0.4,
                pos = { loc = "target", delta = { x = 0, y = 350 } },
                moves =
                {
                    { type = "by", pos = { x = 0, y = - 400 }, duration = 0.65 }
                },
                side = BattleConstants.Side.DEF,
                hideDelay = 0.6,
                hideDuration = 0.25
            },
        },
    },

    hitEffects = SkillEffectTable.skill[BattleConstants.SkillId.JIN_FAN_TIAN_XIA].hitted2.hitEffects,

    hittedParams = SkillEffectTable.skill[BattleConstants.SkillId.JIN_FAN_TIAN_XIA].hitted2.hittedParams,
    dieParams = SkillEffectTable.skill[BattleConstants.SkillId.JIN_FAN_TIAN_XIA].hitted2.dieParams
}

-- 万夫莫敌
SkillEffectTable.skill[BattleConstants.SkillId.WAN_FU_MO_DI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/WanFuMoDi", delay = 0 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    release =
    {
        minDuration = 3.5,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WanFuMoDi/wanfumodi.xml",
                        res = "export/shifa/shifa",
                        delay = 0.5,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.3 }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WanFuMoDi/wanfumodi.xml",
                        res = "export/skill1daoguang/daoguang",
                        delay = 1.5,
                        height = 100,
                        bind = false,
                        toEnvi = true,
                        defFlipX = true
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WanFuMoDi/wanfumodi2.xml",
                        res = "daoguang1/daoguang1",
                        delay = 2.4,
                        height = 150,
                        bind = false,
                        toEnvi = true,
                        side = BattleConstants.Side.ATT
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WanFuMoDi/wanfumodi.xml",
                        res = "daoguang5/daoguang5",
                        delay = 2.4,
                        height = 150,
                        bind = false,
                        toEnvi = true,
                        side = BattleConstants.Side.DEF
                    }
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/WanFuMoDi/wanfumodi2.xml",
                res = "export/shouji1/shouji",
                pos = { loc = 11, delta = { x = 0, y = 100 } },
                delay = 2.5,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            }
        },

        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.3, action = false, delay = 1.1 }
        },

        events =
        {
            { name = "TAUNT", delay = 2.8 }
        },

        camera =
        {
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, delay = 1.1 }
        }
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 2.8 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hitDelay = { 2.5 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    attackerPos = { loc = "target" },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.8 }
    },

    autoCamera = BattleConstants.SkillCameraMoveType.DISABLE
}

-- 天下无双
SkillEffectTable.skill[BattleConstants.SkillId.TIAN_XIA_WU_SHUANG] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/TianXiaWuShuang", delay = 0 }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = - 100 }, duration = 0.1, action = false }
        },
    },

    release =
    {
        minDuration = 4.8,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/TianXiaWuShuang/tianxiawushuang.xml",
                        res = "export/fengjian/fengjian",
                        pos = { x = 0, y = 20 },
                        height = 80,
                        delay = 0.6,
                        defFlipX = true,
                        defFlipY = true,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.4 }
                        }
                    }
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianXiaWuShuang/tianxiawushuang.xml",
                res = "export/baodian2/baodian2",
                pos = { loc = 10, delta = { x = - 80, y = 100 } },
                height = 80,
                delay = 1.0,
                defFlipX = true,
                defFlipY = true,
                bind = false,
                toEnvi = true
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianXiaWuShuang/tianxiawushuang.xml",
                res = "export/baodian2/baodian2",
                pos = { loc = 11, delta = { x = 0, y = 130 } },
                height = 80,
                delay = 1.0,
                defFlipX = true,
                defFlipY = true,
                bind = false,
                toEnvi = true
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianXiaWuShuang/tianxiawushuang.xml",
                res = "export/baodian2/baodian2",
                pos = { loc = 12, delta = { x = 80, y = 100 } },
                height = 80,
                delay = 1.0,
                defFlipX = true,
                defFlipY = true,
                bind = false,
                toEnvi = true
            }
        }
    },

    transferToPos = { x = 0, y = 800 },
    runToPos = { x = 0, y = 300 },

    attackEffect =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianXiaWuShuang/tianxiawushuang.xml",
                res = "export/daoguang/skill1daoguang1",
                height = 80,
                delay = 0.3,
                bind = false,
                toEnvi = false,
                side = BattleConstants.Side.ATT,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianXiaWuShuang/tianxiawushuang.xml",
                res = "export/daoguang2/skill1daoguang2",
                height = 80,
                delay = 1.05,
                bind = false,
                toEnvi = false,
                side = BattleConstants.Side.ATT,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianXiaWuShuang/tianxiawushuang.xml",
                res = "export/daoguang3/daoguang3",
                height = 80,
                delay = 1.5,
                bind = false,
                toEnvi = false,
                side = BattleConstants.Side.ATT,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                },
                events =
                {
                    { name = "SHOW_TEXT", delay = 0.1 }
                }
            },
        },
        lower =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianXiaWuShuang/tianxiawushuang.xml",
                res = "export/skill5daoguang1/skill5daoguang1",
                height = 80,
                delay = 0.3,
                bind = false,
                toEnvi = false,
                side = BattleConstants.Side.DEF,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianXiaWuShuang/tianxiawushuang.xml",
                res = "export/skill5daoguang2/skill5daoguang2",
                height = 80,
                delay = 1.05,
                bind = false,
                toEnvi = false,
                side = BattleConstants.Side.DEF,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianXiaWuShuang/tianxiawushuang.xml",
                res = "export/daoguang3/daoguang3",
                scale = { x = - 1, y = - 1 },
                height = 200,
                delay = 1.5,
                bind = false,
                toEnvi = false,
                side = BattleConstants.Side.DEF,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                },
                events =
                {
                    { name = "SHOW_TEXT", delay = 0.1 }
                }
            },
        }
    },

    goBackEffect =
    {
        upper =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianXiaWuShuang/tianxiawushuang.xml",
                res = "export/baodian2/baodian2",
                height = 80,
                scale = 0.6,
                bind = false,
                toEnvi = true,
                side = BattleConstants.Side.ATT,
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianXiaWuShuang/tianxiawushuang.xml",
                res = "export/baodian1/baodian1",
                height = 80,
                scale = 0.6,
                bind = false,
                toEnvi = true,
                side = BattleConstants.Side.DEF,
            }
        }
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/TianXiaWuShuang/tianxiawushuang.xml",
                    res = "export/baodian1/baodian1",
                    bind = false,
                    toEnvi = true
                }
            }
        }
    },
    hitActDelaySinceEffect = 0,

    hitDelay =
    {
        [4] = 0.3,
        [5] = 0.35,
        [6] = 0.4,
        [2] = 1.05,
        [1] = 1.10,
        [3] = 1.6,
        [15] = 0.3,
        [14] = 0.35,
        [13] = 0.4,
        [10] = 1.05,
        [11] = 1.10,
        [12] = 1.6
    },
    hitSequence = BattleConstants.TroopSequence.FIXED,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 }
    },

    heroSkillActionSide = BattleConstants.Side.BOTH
}

-- 风卷残云
SkillEffectTable.skill[BattleConstants.SkillId.FENG_JUAN_CAN_YUN] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    operations =
    {
        --        { type = "sound", file = "skill/HaiXiaoFengJuan", delay = 0.25 }
    },

    ---------------------------------------

    release =
    {
        events =
        {
            { name = "BUFF_SELF", delay = 0 },
            { name = "HIDE_HERO_AND_CREATE_VORTEX", delay = 0.8 }
        }
    },

    finish =
    {
        events =
        {
            { name = "SHOW_HERO" }
        }
    },

    vortex =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/FengJuanCanYun/sunquan.xml",
        res = "export/longjuanfeng/longjuanfeng",
        vortexParams =
        {
            velocity = math.pi / 2,
            radius = 40,
            altitude = 500,
            avatatInProbability = 0.55,
            seek = 5000,
            gravity = 4000,
        }
    },

    hitDelay = { 1.7, 2.3 },
    hitSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 4.4 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    multiHitTotal = 10,
    multiHitDelays = { 0.1, 0.25, 0.35, 0.5, 0.65, 0.75, 0.9, 1.15, 1.25, 1.4 }
}

-- 罗刹断魂
SkillEffectTable.skill[BattleConstants.SkillId.LUO_CHA_DUAN_HUN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },


    operations =
    {
        { type = "sound", file = "skill/LuoShaDuanHun", delay = 0.6 }
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.2, action = false }
        }
    },

    release =
    {
        minDuration = 4.3,

        events =
        {
            { name = "PUSH_ENEMIES_TO_CENTER", delay = 0.5 },
            { name = "THROW_ENEMIES_TO_SPACE", delay = 1.3 },
            { name = "ATTACK_STAGE_1", delay = 2.1 },
            { name = "DROP_ENEMIES_TO_EARTH", delay = 3.2 },
            { name = "ATTACK_STAGE_2", delay = 3.5 }
        }
    },

    pushTargetPos = { loc = 14 },

    throwEffects =
    {
        attack =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LuoChaDuanHun/sunshangxiang.xml",
                    res = "export/gongji2/gongji2",
                    bind = false,
                    toEnvi = true,
                    side = BattleConstants.Side.ATT,
                    events =
                    {
                        { name = "THROW", delay = 0.3 }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/LuoChaDuanHun/sunshangxiang.xml",
                    res = "export/gongji2_5/gongji2_5",
                    bind = false,
                    toEnvi = true,
                    side = BattleConstants.Side.DEF,
                    events =
                    {
                        { name = "THROW", delay = 0.35 }
                    }
                }
            }
        },
        hit =
        {
            type = "dragonBones",
            file = "Data/Art/DragonBones/battle/skill/LuoChaDuanHun/sunshangxiang1.xml",
            res = "export/shouji3/shouji3",
            height = BattleConfig.Troop.TROOP_HEIGHT,
            operations =
            {
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
            }
        },
        flyWheelUp =
        {
            type = "dragonBones",
            file = "Data/Art/DragonBones/battle/skill/LuoChaDuanHun/sunshangxiang.xml",
            res = "red/red",
            height = BattleConfig.Troop.TROOP_HEIGHT,
            hideDelay = 0.35,
            hideDuration = 0.15,
            operations =
            {
                { type = "moveHeight", height = 3000, duration = 0.5 }
            }
        }
    },

    attackEffects =
    {
        flyWheelsAttacking =
        {
            type = "dragonBones",
            file = "Data/Art/DragonBones/battle/skill/LuoChaDuanHun/sunshangxiang.xml",
            res = "export/shoujihe/shoujihe",
            height = BattleConfig.Troop.TROOP_HEIGHT,
            events =
            {
                { name = "hitted", delay = 0.15 },
                { name = "hitted", delay = 0.25 },
                { name = "hitted", delay = 0.45 },
                { name = "hitted", delay = 0.55 },
                { name = "hitted", delay = 0.8 },
                { name = "hitted", delay = 0.95 }
            }
        },

        flyWheelDown =
        {
            type = "dragonBones",
            file = "Data/Art/DragonBones/battle/skill/LuoChaDuanHun/sunshangxiang.xml",
            res = "red/red",
            height = 2000,
            hideDelay = 0.3,
            operations =
            {
                { type = "moveHeight", height = 0, ease = "DoEaseOut", easeParams = { 3 }, duration = 0.3 }
            }
        },

        ultimateAttacking =
        {
            type = "dragonBones",
            file = "Data/Art/DragonBones/battle/skill/LuoChaDuanHun/sunshangxiang1.xml",
            res = "export/shouji2/shouji2",
            operations =
            {
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
            },
            events =
            {
                { name = "hittedUltimate", delay = 0 }
            }
        }
    },

    controlMultiHitByPlayer = true,

    multiHitTotal = 7,
    multiHitCritAt = 7,

    hitted =
    {
        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/LuoChaDuanHun/sunshangxiang1.xml",
                        res = "export/shouji1/shouji1",
                        height = BattleConfig.Troop.TROOP_HEIGHT,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                        }
                    }
                }
            }
        },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.NONE, proportion = 0.5 }
        },
    },

    hittedUltimate =
    {
        attackerPos = { loc = 14 },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.BACK, params = { backDist = 200 }, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
        },
    },
}

-- 傲啸四方
SkillEffectTable.skill[BattleConstants.SkillId.AO_XIAO_SI_FANG] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/AoXiaoSiFang", delay = 0.1 }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu1.xml",
                        res = "export/shoushang_fa1/shoushang_fa1",
                        delay = 0,
                        bind = true,
                        toEnvi =
                        false,
                        side = BattleConstants.Side.ATT
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu2.xml",
                        res = "export/juqi/juqi",
                        delay = 0.3,
                        bind = false,
                        toEnvi = true,
                        height = 100
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu1.xml",
                        res = "export/shoushang_fa5/shoushang_fa5",
                        delay = 0,
                        bind = true,
                        toEnvi = false,
                        side = BattleConstants.Side.DEF
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu2.xml",
                        res = "export/jiaoxia/jiaoxia",
                        delay = 0.3,
                        bind = false,
                        toEnvi = true
                    }
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu1.xml",
                res = "export/gongji1_fa1/gongji1_fa1",
                delay = 1.3,
                pos = { loc = "target", delta = { x = 0, y = 200 } },
                height = 100,
                side = BattleConstants.Side.ATT,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu2.xml",
                res = "export/gongji1_fa5/gongji1_fa5",
                delay = 1.3,
                pos = { loc = "target", delta = { x = 0, y = - 200 } },
                height = 100,
                side = BattleConstants.Side.DEF,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu2.xml",
                res = "export/gongji2_fa1/gongji2_fa1",
                delay = 2.1,
                pos = { loc = "target" },
                side = BattleConstants.Side.ATT,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu1.xml",
                res = "export/gongji2_fa5/gongji2_fa5",
                delay = 2.1,
                pos = { loc = "target" },
                side = BattleConstants.Side.DEF,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu1.xml",
                res = "export/gongji3_fa1/gongji3_fa1",
                delay = 2.4,
                pos = { loc = "target" },
                scale = 1.3,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.1 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.2 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.3 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.4 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.5 },
                }
            }
        },

        events =
        {
            { name = "HIDE", delay = 0.8 },
            { name = "TRANSFER_1", delay = 1.1 },
            { name = "TRANSFER_2", delay = 1.6 },
            { name = "SHOW", delay = 3.0 },
        }
    },

    transfer =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu1.xml",
        res = "export/chuxian/chuxian",
        height = 100
    },

    hitDelay = { 0 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 3.0 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    multiHitTotal = 7,
    multiHitDelays = { 1.3, 2.1, 2.5, 2.6, 2.7, 2.8, 2.9 },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 }
    },

    autoCamera = false
}

-- 飞虹横江
SkillEffectTable.skill[BattleConstants.SkillId.FEI_HONG_HENG_JIANG] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    useSkillAction = true,

    ---------------------------------------

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu1.xml",
                        res = "export/shoushang_fa1/shoushang_fa1",
                        delay = 0,
                        bind = true,
                        toEnvi = false,
                        side = BattleConstants.Side.ATT
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu2.xml",
                        res = "export/juqi/juqi",
                        delay = 0.3,
                        bind = false,
                        toEnvi = true,
                        height = 100
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu1.xml",
                        res = "export/shoushang_fa5/shoushang_fa5",
                        delay = 0,
                        bind = true,
                        toEnvi = false,
                        side = BattleConstants.Side.DEF
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu2.xml",
                        res = "export/jiaoxia/jiaoxia",
                        delay = 0.3,
                        bind = false,
                        toEnvi = true
                    }
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu2.xml",
                res = "export/gongji1_fa5/gongji1_fa5",
                delay = 1.3,
                pos = { loc = "target", delta = { x = 0, y = - 200 } },
                height = 100,
                side = BattleConstants.Side.ATT,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu1.xml",
                res = "export/gongji1_fa1/gongji1_fa1",
                delay = 1.3,
                pos = { loc = "target", delta = { x = 0, y = 200 } },
                height = 100,
                side = BattleConstants.Side.DEF,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                }
            }
        },

        events =
        {
            { name = "HIDE", delay = 0.8 },
            { name = "FIRST_ATT", delay = 1.1 },
            { name = "ADDITIONAL_ATT_AND_SHOW", delay = 1.6 },
        }
    },

    transfer =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu1.xml",
        res = "export/chuxian/chuxian",
        height = 100
    },

    additionalAttackHitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu2.xml",
                    res = "export/gongji2_fa1/gongji2_fa1",
                    bind = false,
                    toEnvi = true,
                    side = BattleConstants.Side.DEF,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/AoXiaoSiFang/xushu1.xml",
                    res = "export/gongji2_fa5/gongji2_fa5",
                    bind = false,
                    toEnvi = true,
                    side = BattleConstants.Side.ATT,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                    }
                }
            }
        }
    }
}

-- 万剑归宗
SkillEffectTable.skill[BattleConstants.SkillId.WAN_JIAN_GUI_ZONG] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/WanJianGuiZong", delay = 0.6 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WanJianGuiZong/yuanshao.xml",
                        res = "export/shifa2/shifa2",
                        bind = true,
                        toEnvi = true
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WanJianGuiZong/yuanshao.xml",
                        res = "export/shifa_jian/shifa_jian",
                        delay = 0.3,
                        height = 100,
                        bind = false,
                        toEnvi = true,
                        side = BattleConstants.Side.ATT
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WanJianGuiZong/yuanshao.xml",
                        res = "export/shifa_jian5/shifa_jian5",
                        delay = 0.3,
                        height = 100,
                        bind = false,
                        toEnvi = true,
                        side = BattleConstants.Side.DEF
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WanJianGuiZong/yuanshao.xml",
                        res = "export/shifa1/shifa1",
                        bind = true,
                        toEnvi = true
                    }
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/WanJianGuiZong/yuanshao.xml",
                res = "export/danjian/danjian",
                pos = { x = - 300, y = - 100 },
                delay = 1.5,
                rotate =
                {
                    from = { pos = { x = - 300, y = 0 } },
                    to = { pos = { x = - 300, y = 200 } }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/WanJianGuiZong/yuanshao.xml",
                res = "export/danjian/danjian",
                pos = { x = - 150, y = - 50 },
                delay = 1.5,
                rotate =
                {
                    from = { pos = { x = - 150, y = 0 } },
                    to = { pos = { x = - 150, y = 200 } }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/WanJianGuiZong/yuanshao.xml",
                res = "export/danjian/danjian",
                pos = { x = 150, y = - 50 },
                delay = 1.5,
                rotate =
                {
                    from = { pos = { x = 150, y = 0 } },
                    to = { pos = { x = 150, y = 200 } }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/WanJianGuiZong/yuanshao.xml",
                res = "export/danjian/danjian",
                pos = { x = 300, y = - 100 },
                delay = 1.5,
                rotate =
                {
                    from = { pos = { x = 300, y = 0 } },
                    to = { pos = { x = 300, y = 200 } }
                }
            }
        }
    },

    hitDelay = { 1.5, 1.6 },
    hitSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/WanJianGuiZong/yuanshao.xml",
                    res = "export/baodian/baodian",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                    }
                }
            }
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1.5, 1.7 },
    buffFriendActSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.BACK, proportion = 1 }
    }
}

-- 百战雄狮
SkillEffectTable.skill[BattleConstants.SkillId.BAI_ZHAN_XIONG_SHI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/BaiZhanXiongShi" }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = - 100 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaiZhanXiongShi/menghuo.xml",
                        res = "export/shizi/shizi",
                        delay = 0.4,
                        height = 120,
                        bind = false,
                        toEnvi = true,
                        sortLevel = - 1
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaiZhanXiongShi/menghuo.xml",
                        res = "export/ying/ying",
                        delay = 1.6,
                        height = 120,
                        bind = false,
                        toEnvi = true,
                        sortLevel = - 1
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaiZhanXiongShi/menghuo.xml",
                        res = "export/dimian/dimian",
                        delay = 0.4,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                        }
                    }
                }
            }
        },

        events =
        {
            { name = "RELEASE_LIONS", delay = 0.5 },
            { name = "RELEASE_EAGLES", delay = 1.9 }
        }
    },

    lionAtt =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/BaiZhanXiongShi/menghuo.xml",
        res = "export/shizi_1/shizi_1",
        scale = 0.8,
        showDuration = 0.1,
        hideDelay = 1.3,
        hideDuration = 0.2,
        moves =
        {
            { type = "by", pos = { x = 0, y = 1000 }, duration = 1.6 }
        },
        operations =
        {
            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
        }
    },
    lionDef =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/BaiZhanXiongShi/menghuo.xml",
        res = "export/shizi_5/shizi_5",
        scale = 0.8,
        showDuration = 0.1,
        hideDelay = 1.3,
        hideDuration = 0.2,
        moves =
        {
            { type = "by", pos = { x = 0, y = - 1000 }, duration = 1.6 }
        },
        operations =
        {
            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
        }
    },

    eagleAtt =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/FengHuangTianYi/fenghuangtianyi2.xml",
        res = "export/fenghuang1/fenghuang1",
        scale = 0.6,
        height = 200,
        operations =
        {
            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
        }
    },
    eagleDef =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/FengHuangTianYi/fenghuangtianyi1.xml",
        res = "export/fenghuang5/fenghuang5",
        scale = 0.6,
        height = 200,
        operations =
        {
            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
        }
    },

    hitDelay = { 1.1, 1.5 },
    hitSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,

    buffFriendActDelay = { 2.7 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    multiHitTotal = 7,
    multiHitDelays = { 0, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6 },

    attackerPos = { loc = "target", delta = { x = 0, y = - 100 } },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, params = { backDist = 20 }, proportion = 0.1 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 1 }
    }
}

-- 巨象护体
SkillEffectTable.skill[BattleConstants.SkillId.JU_XIANG_HU_TI] =
{
    operations =
    {
        { type = "sound", file = "skill/JuXiangHuTi" }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/BaiZhanXiongShi/menghuo.xml",
                        res = "export/daxiang/daxiang",
                        height = 120,
                        bind = false,
                        toEnvi = true,
                        sortLevel = - 1
                    }
                }
            }
        }
    },

    buffFriendActDelay = { 0.1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC
}

-- 伏兵冲锋
SkillEffectTable.skill[BattleConstants.SkillId.FU_BING_CHONG_FENG] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    release =
    {
        minDuration = 1.6,

        camera =
        {
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE },
        }
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    separationAttack =
    {
        bornPoint = { loc = "target", delta = { x = 0, y = - 1000 } },

        hideFriends = true,

        disappearDelay = 0.3,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/FuBingChongFeng/shouchengdaoche.xml",
                        res = "export/shouchengdaoche/shouchengdaoche",
                        height = 120,
                        delay = 1,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/FuBingChongFeng/shouchengdaoche.xml",
                        res = "export/yanwu/yanwu",
                        delay = 1,
                        bind = false,
                        toEnvi = true,
                        sortLevel = 1
                    }
                },
                -- operations =
                -- {
                --     { type = "shader", shaderType = ShaderType.glow, shaderParmas = { cc.c3b(4, 244, 244), 15 }, delay = 0.1, duration = 0.3, reverse = false, keep = true },
                --     { type = "shader", shaderType = ShaderType.glow, shaderParmas = { cc.c3b(4, 244, 244), 15 }, delay = 0.45, duration = 0.1, reverse = true, keep = false }
                -- }
            },
        },

        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 5 } }, duration = 1, ease = "DoEaseIn", easeParams = { 3 } },
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 100 } }, duration = 0.3, delay = 1.1, ease = "DoEaseOut", easeParams = { 2 } }
        }
    },

    hitDelay = { 0 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, params = { backDist = 150 }, proportion = 0.5 },
        { animation = BattleConstants.HittedAnimation.FLY, params = { backDist = 150, height = 80 }, proportion = 1 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    },

    attackerPos = { loc = "target", delta = { x = 0, y = - 100 } }
}

-- 伏兵冲锋2(拓展)
SkillEffectTable.skill[BattleConstants.SkillId.FU_BING_CHONG_FENG2] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.FU_BING_CHONG_FENG])

-- 烈火杀阵
SkillEffectTable.skill[BattleConstants.SkillId.LIE_HUO_SHA_ZHEN] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    release =
    {
        minDuration = 1.6,

        camera =
        {
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE },
        }
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    separationAttack =
    {
        bornPoint = { loc = "target", delta = { x = 0, y = 270 } },

        hideFriends = false,

        disappearDelay = 0.3,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/LieHuoShaZhen/shandipenhuoche.xml",
                        res = "export/shandipenhuoche-5/shandipenhuoche-5",
                        pos = { x = 0, y = - 100 },
                        height = 120,
                        delay = 0.45,
                        bind = false,
                        toEnvi = true,
                        side = BattleConstants.Side.ATT,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        }
                    }
                },
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/LieHuoShaZhen/shandipenhuoche.xml",
                        res = "export/shandipenhuoche-1/shandipenhuoche-1",
                        pos = { x = 0, y = 100 },
                        height = 120,
                        delay = 0.45,
                        bind = false,
                        toEnvi = false,
                        side = BattleConstants.Side.DEF,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        }
                    },
                }
            }
        }
    },

    hitDelay = { 0 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, params = { backDist = 20 }, proportion = 0.2 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 1 }
    },

    attackerPos = { loc = "target", delta = { x = 0, y = 100 } },

    multiHitTotal = 5,
    multiHitDelays = { 0, 0.1, 0.2, 0.3, 0.4, 0.5 }
}

-- 烈火杀阵2(拓展)
SkillEffectTable.skill[BattleConstants.SkillId.LIE_HUO_SHA_ZHEN2] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.LIE_HUO_SHA_ZHEN])

-- 南疆蛊毒
SkillEffectTable.skill[BattleConstants.SkillId.NAN_JIANG_GU_DU] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    release =
    {
        minDuration = 1.6,

        effectsOnMe =
        {
            hero =
            {
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/NanJiangGuDu/xiezizhanche.xml",
                        res = "export/yanwu/yanwu",
                        scale = { x = 2, y = 2 },
                        bind = false,
                        toEnvi = true
                    }

                }
            }
        },

        camera =
        {
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE },
        }
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    separationAttack =
    {
        bornPoint = { loc = "target", delta = { x = 0, y = 270 } },

        hideFriends = false,

        disappearDelay = 0.3,

        effectsOnMe =
        {
            hero =
            {
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/NanJiangGuDu/xiezizhanche.xml",
                        res = "export/yanwu/yanwu",
                        scale = { x = 2, y = 2 },
                        bind = false,
                        toEnvi = true
                    }
                }
            }
        }
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/NanJiangGuDu/xiezizhanche.xml",
                    res = "export/shouji/shouji",
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                }
            }
        }
    },

    hitDelay = { 0.35 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 }
    },

    attackerPos = { loc = "target", delta = { x = 0, y = 100 } },
}

-- 南疆蛊毒2(拓展)
SkillEffectTable.skill[BattleConstants.SkillId.NAN_JIANG_GU_DU2] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.NAN_JIANG_GU_DU])

-- 巨象冲击
SkillEffectTable.skill[BattleConstants.SkillId.JU_XIANG_CHONF_JI] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    release =
    {
        minDuration = 1.6,

        camera =
        {
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE },
        }
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    separationAttack =
    {
        bornPoint = { loc = "target", delta = { x = 0, y = - 300 } },

        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 50 } }, duration = 0.65, ease = "DoEaseIn", easeParams = { 2 } }
        },

        operations =
        {
            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.2 },
            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.3 },
            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.4 },
            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.5 },
            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.6 },
            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.7 }
        },
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/JuXiangChongJi/pingyuanzhanxiang.xml",
                    res = "export/pingyuanzhanxiang/pingyuanzhanxiang",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = false,
                    toEnvi = false,
                    defFlipX = true,
                    defFlipY = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                }
            }
        }
    },

    hitDelay = { 0, 0, 0.2 },
    hitSequence = BattleConstants.TroopSequence.BACK_TO_FRONT,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.FLY, params = { backDist = 120, height = 100 }, proportion = 1 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    },

    attackerPos = { loc = "target", delta = { x = 0, y = - 100 } }
}

-- 巨象冲击2(拓展)
SkillEffectTable.skill[BattleConstants.SkillId.JU_XIANG_CHONF_JI2] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.JU_XIANG_CHONF_JI])

-- 巨兽奔袭
SkillEffectTable.skill[BattleConstants.SkillId.JU_SHOW_BEN_XI] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    release =
    {
        camera =
        {
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, duration = 1 },
        }
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    separationAttack =
    {
        bornPoint = { loc = "target", delta = { x = 0, y = - 1000 } },

        hideFriends = true,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/YiQiDangQian/wanmabenteng.xml",
                        res = "chongfeng/chongfeng",
                        delay = 1.1,
                        height = 60,
                        bind = true,
                        defFlipX = true,
                        defFlipY = true
                    }
                },

                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.8 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 1.0 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 1.2 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 1.4 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 1.6 }
                }
            }
        },

        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = 300 } }, duration = 1.6, ease = "DoEaseIn", easeParams = { 3 } }
        },
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/hitted/CloseAttHitted/putonggongji.xml",
                    res = "export/putonggongji/putonggongji",
                    bind = false,
                    toEnvi = true,
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                }
            }
        }
    },

    hitDelay = { 0, 0, 0.2 },
    hitSequence = BattleConstants.TroopSequence.BACK_TO_FRONT,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.FLY, params = { backDist = 70, height = 90 }, freezeDuration = 0.2, proportion = 0.5 },
        { animation = BattleConstants.HittedAnimation.FLY, params = { backDist = 150, height = 120 }, freezeDuration = 0.4, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    },

    attackerPos = { loc = "target", delta = { x = 0, y = - 100 } }
}
-- 巨兽奔袭2(拓展)
SkillEffectTable.skill[BattleConstants.SkillId.JU_SHOW_BEN_XI2] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.JU_SHOW_BEN_XI])

-- 火龙出水
SkillEffectTable.skill[BattleConstants.SkillId.HUO_LONG_CHU_SHUI] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ChiDiQianLi/chiditianli.xml",
                        res = "export/shi_fa/shi_fa",
                        pos = { x = - 20, y = 110 },
                        height = 80,
                        bind = false,
                        toEnvi = true,
                        rotate = { rotate = 0 },
                        side = BattleConstants.Side.ATT
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ChiDiQianLi/chiditianli.xml",
                        res = "export/shi_fa/shi_fa",
                        pos = { x = 20, y = 110 },
                        height = 80,
                        bind = false,
                        toEnvi = true,
                        rotate = { rotate = 0 },
                        side = BattleConstants.Side.ATT,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.6 }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ChiDiQianLi/chiditianli.xml",
                        res = "export/shi_fa/shi_fa",
                        pos = { x = - 20, y = - 110 },
                        height = 80,
                        bind = false,
                        toEnvi = true,
                        scale = cc.p(-1,1),
                        rotate = { rotate = - 35 },
                        side = BattleConstants.Side.DEF
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/ChiDiQianLi/chiditianli.xml",
                        res = "export/shi_fa/shi_fa",
                        pos = { x = 20, y = - 110 },
                        height = 80,
                        bind = false,
                        toEnvi = true,
                        scale = cc.p(-1,1),
                        rotate = { rotate = - 35 },
                        side = BattleConstants.Side.DEF,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.6 }
                        }
                    }
                }
            }
        },

        heroMoves =
        {
            { type = "by", pos = { x = 0, y = - 100 }, duration = 0.1, delay = 0.6 },
            { type = "by", pos = { x = 0, y = 100 }, duration = 1, delay = 0.7 },
        },

        events =
        {
            { name = "HIT", delay = 0.9 }
        },

        camera =
        {
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, delay = 0.8, duration = 0.1 },
        }
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/ChiDiQianLi/chiditianli.xml",
                    res = "export/shou_ji/shou_ji",
                    bind = false,
                    toEnvi = true,
                    defFlipX = true,
                    pos = { x = { - 50, 50 }, y = { - 50, 50 } }
                }
            }
        }
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    },

    attackerPos = { loc = "target", delta = { x = 0, y = - 100 } },

    heroSkillActionSide = BattleConstants.Side.DEF
}

-- 火龙出水2(拓展)
SkillEffectTable.skill[BattleConstants.SkillId.HUO_LONG_CHU_SHUI2] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.HUO_LONG_CHU_SHUI])

-- 破城猛击
SkillEffectTable.skill[BattleConstants.SkillId.PO_CHENG_MENG_JI] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    release =
    {
        minDuration = 1.6,

        camera =
        {
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE },
        }
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    separationAttack =
    {
        bornPoint = { loc = "target", delta = { x = 0, y = - 1000 } },

        hideFriends = true,

        disappearDelay = 0.3,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/FuBingChongFeng/shouchengdaoche.xml",
                        res = "export/shouchengdaoche/shouchengdaoche",
                        height = 120,
                        delay = 1,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/FuBingChongFeng/shouchengdaoche.xml",
                        res = "export/yanwu/yanwu",
                        delay = 1,
                        bind = false,
                        toEnvi = true,
                        sortLevel = 1
                    }
                },
                -- operations =
                -- {
                --     { type = "shader", shaderType = ShaderType.glow, shaderParmas = { cc.c3b(4, 244, 244), 15 }, delay = 0.1, duration = 0.3, reverse = false, keep = true },
                --     { type = "shader", shaderType = ShaderType.glow, shaderParmas = { cc.c3b(4, 244, 244), 15 }, delay = 0.45, duration = 0.1, reverse = true, keep = false }
                -- }
            },
        },

        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 5 } }, duration = 1, ease = "DoEaseIn", easeParams = { 3 } },
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 100 } }, duration = 0.3, delay = 1.1, ease = "DoEaseOut", easeParams = { 2 } }
        }
    },

    hitDelay = { 0 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, params = { backDist = 150 }, proportion = 0.5 },
        { animation = BattleConstants.HittedAnimation.FLY, params = { backDist = 150, height = 80 }, proportion = 1 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    },

    attackerPos = { loc = "target", delta = { x = 0, y = - 100 } }
}

-- 破城猛击2(拓展)
SkillEffectTable.skill[BattleConstants.SkillId.PO_CHENG_MENG_JI2] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.PO_CHENG_MENG_JI])

-- 烈焰流星
SkillEffectTable.skill[BattleConstants.SkillId.LIE_YAN_LIU_XING] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    release =
    {
        minDuration = 1.5,

        events =
        {
            { name = "SHOOT", delay = 0.5 }
        },

        camera =
        {
            { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = BattleConfig.Camera.SKILL_FOCUS_SIDE_SCALE, delay = 0.4, duration = 0.2 },
        }
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    hitEffects =
    {
        troop =
        {
            operations =
            {
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
            }
        }
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    },

    attackerPos = { loc = "target" }
}

-- 烈焰流星2(拓展)
SkillEffectTable.skill[BattleConstants.SkillId.LIE_YAN_LIU_XING2] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.LIE_YAN_LIU_XING])

-- 烈焰地狱
SkillEffectTable.skill[BattleConstants.SkillId.LIE_YAN_DI_YU] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    separationAttack =
    {
        bornPoint = { loc = "target", y = - 800 },
        disappearPoint = { loc = "target", y = 1000 },

        hideFriends = true,
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/HuoLongJiangShi/shouji.xml",
                    res = "export/shouji/shouji",
                    scale = 0.7,
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                }
            }
        }
    },

    hitDelay = { 0.3, 0, 0.3 },
    hitSequence = BattleConstants.TroopSequence.LEFT_TO_RIGHT,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.FLY, params = { backDist = 150, height = 80 }, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 1 }
    },

    attackerPos = { loc = "target", delta = { x = 0, y = - 100 } }
}

-- 烈焰地狱2(拓展)
SkillEffectTable.skill[BattleConstants.SkillId.LIE_YAN_DI_YU2] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.LIE_YAN_DI_YU])

-- 连弩狂涛
SkillEffectTable.skill[BattleConstants.SkillId.LIAN_NU_KUANG_XIAO] =
{
    release =
    {
        events =
        {
            { name = "SHOOT", delay = 0.1 }
        }
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 0.5 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.5 },
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    }
}

-- 连弩狂涛2（拓展）
SkillEffectTable.skill[BattleConstants.SkillId.LIAN_NU_KUANG_XIAO2] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.LIAN_NU_KUANG_XIAO])

-- 偃旗息鼓
SkillEffectTable.skill[BattleConstants.SkillId.YAN_QI_XI_GU] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    release =
    {
        minDuration = 2.6,

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "action",
                        file = "Data/Art/Action/battle/effect_zhanche_nu1.action",
                        res = "attack",
                        scale = { x = 1, y = 1 },
                        pos = {x = 0, y = -100},
                        bind = false,
                        toEnvi = true
                    }

                }
            }
        },
        effectsOnFriend =
            {
                troop =
                {
                    upper =
                    {
                        {
                            type = "action",
                            file = "Data/Art/Action/battle/effect_zhanche_nu1.action",
                            res = "hurt3",
                            bind = false,
                            toEnvi = false,
                            pos  = {x = -240, y = 240}
                            -- hideDelay = 0.5,
                            -- hideDuration = 0.3,
                        }
                    }
                }
            },
        effectsOnFriendDelay = { 0.8, 0.8, 0.8 },
        effectsOnFriendSequence = BattleConstants.TroopSequence.COLOMN_CW,
    },

    finish =
    {
        camera =
        {
            { type = "unfocus" }
        }
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/NanJiangGuDu/xiezizhanche.xml",
                    res = "export/shouji/shouji",
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    }
                }
            }
        }
    },

    hitDelay = { 0.35 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1.5 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    attackerPos = { loc = "target", delta = { x = 0, y = 100 } },
}

-- 偃旗息鼓2（拓展）
SkillEffectTable.skill[BattleConstants.SkillId.YAN_QI_XI_GU2] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.YAN_QI_XI_GU])

-- 资源部队技能
SkillEffectTable.skill[BattleConstants.SkillId.RES_TROOP_SKILL] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    useSkillAction = true,

    release =
    {
        events =
        {
            { name = "ATTACK", delay = 0.1 },
            { name = "GO_BACK", delay = 1.5 }
        }
    },

    chargePos = { loc = 11, delta = { x = 0, y = - 150 } },

    dirt =
    {
        lower =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HanYueSuiYan/hanyuesuishi.xml",
                res = "export/shifadilie/shifadilie",
                delay = 0.1,
                bind = false,
                toEnvi = true,
                pos = { x = 0, y = 50 },
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
        }
    },

    preloadsForTroopsOtherSkill =
    {
        { type = "dragonBones", file = "Data/Art/DragonBones/battle/skill/TianDiTongShou/tianditongshou.xml" },
        { type = "dragonBones", file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml" }
    }
}

-- 资源部队自爆
SkillEffectTable.skill[BattleConstants.SkillId.RES_TROOP_TRIGGER] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    ---------------------------------------

    release =
    {
        effectsOnMe =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/TianDiTongShou/tianditongshou.xml",
                        res = "export/bao_zha/bao_zha",
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                        }
                    }
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml",
                res = "huo/huo",
                delay = 0.4,
                pos = { loc = 11, delta = { x = - 150, y = - 50 } },
                attFlipX = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml",
                res = "huo/huo",
                delay = 0.5,
                pos = { loc = 11, delta = { x = 150, y = 50 } },
                attFlipX = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml",
                res = "huo/huo",
                delay = 0.6,
                pos = { loc = 14, delta = { x = 200, y = 100 } },
                attFlipX = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml",
                res = "huo/huo",
                delay = 0.7,
                pos = { loc = 14, delta = { x = - 200, y = - 100 } },
                attFlipX = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml",
                res = "huo/huo",
                delay = 0.8,
                pos = { loc = 14, delta = { x = 0, y = 150 } },
                attFlipX = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                }
            },
        },
    },


    hitDelay = { 0.5, 0.8 },
    hitSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.FLY, { backDist = 100, height = 50 }, proportion = 0.5 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    },

    ---------------------------------------

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,
}

-- 破碎虚空
SkillEffectTable.skill[BattleConstants.SkillId.PO_SUI_XU_KONG] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/PoSuiXuKong", delay = 0.4 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 350 } }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/PoSuiXuKong/zhangliao.xml",
                        res = "export/daoguang1/daoguang1",
                        delay = 0.5,
                        pos = { x = 0, y = 20 },
                        bind = false,
                        toEnvi = true,
                        defFlipX = true,
                        defFlipY = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/PoSuiXuKong/xuanzhuanci.xml",
                        res = "export/xuanzhuanci/xuanzhuanci",
                        delay = 1.5,
                        height = 80,
                        rotate =
                        {
                            from = { pos = { x = 0, y = 0 }, height = 80 },
                            to = { pos = { x = 0, y = 100 }, height = 80 }
                        },
                        bind = false,
                        toEnvi = true,
                        events =
                        {
                            { name = "ATTACK", delay = 0.2 }
                        },
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.1 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.2 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.3 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.4 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.5 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.6 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.7 },
                        }
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/PoSuiXuKong/zhangliao.xml",
                        res = "export/daoguang2/daoguang2",
                        delay = 3,
                        pos = { x = 0, y = - 40 },
                        bind = false,
                        toEnvi = true,
                        defFlipX = true
                    }
                }
            }
        },

        effectsOnGround =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/PoSuiXuKong/liefeng.xml",
                res = "export/liefeng/liefeng",
                delay = 0.2,
                pos = { loc = "target", delta = { x = 0, y = - 150 } },
                defFlipX = true,
                defFlipY = true,
                events =
                {
                    { name = "ABSORB", delay = 0.35, params = { pos = { loc = "target", delta = { x = 0, y = - 160 } } } }
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/PoSuiXuKong/zhangliao.xml",
                res = "export/baozha/baozha",
                delay = 3,
                pos = { loc = "target", delta = { x = 0, y = - 160 } },
                events =
                {
                    { name = "ULTIMATE_ATTACK", delay = 0.1 },
                },
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                }
            }
        }
    },

    controlMultiHitByPlayer = true,

    multiHitTotal = 6,
    multiHitCritAt = 6,

    hitted1 =
    {
        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.NONE, proportion = 1 }
        },
    },

    hitted2 =
    {
        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.BACK, params = { backDist = 20 }, freezeDuration = 0.2, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
        },
    }
}

-- 阴阳连击
SkillEffectTable.skill[BattleConstants.SkillId.YIN_YANG_LIAN_JI] =
{
    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/PoSuiXuKong/xuanzhuanci.xml",
                        res = "export/xuanzhuanci/xuanzhuanci",
                        height = 80,
                        rotate = { from = { pos = { x = 0, y = 0 }, height = 80 }, to = { pos = { x = 0, y = 100 }, height = 80 } },
                        bind = false,
                        toEnvi = true,
                        delay = 0.5,
                        events =
                        {
                            { name = "ATTACK", delay = 0.2, params = { combo = 1 } },
                            { name = "ATTACK", delay = 0.4, params = { combo = 2 } },
                            { name = "ATTACK", delay = 0.6, params = { combo = 3 } }
                        },
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.1 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.2 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.3 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.4 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.5 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.6 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.7 },
                        }
                    }
                }
            }
        }
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, params = { backDist = 20 }, freezeDuration = 0.2, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.5 }
    }
}

-- 太极真言
SkillEffectTable.skill[BattleConstants.SkillId.TAI_JI_ZHEN_YAN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/TaiJiZhenYan", delay = 0.2 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/TaiJiZhenYan/lusu.xml",
                        res = "export/dilie/dilie",
                        pos = { x = 40, y = 35 },
                        delay = 1.7,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        },
                        side = BattleConstants.Side.ATT
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/TaiJiZhenYan/lusu.xml",
                        res = "export/dilie/dilie",
                        pos = { x = - 30, y = - 40 },
                        delay = 1.7,
                        bind = false,
                        toEnvi = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        },
                        side = BattleConstants.Side.DEF
                    }
                }
            }
        },

        events =
        {
            { name = "hitted1", delay = 2.5 },
            { name = "CREATE_VORTEXES", delay = 3.6 },
            { name = "hitted2", delay = 3.8 },
            { name = "hitted2", delay = 3.95 },
            { name = "hitted2", delay = 4.1 },
            { name = "hitted2", delay = 4.25 },
            { name = "hitted2", delay = 4.4 },
            { name = "hitted2", delay = 4.55 },
            { name = "hitted2", delay = 4.7 },
            { name = "hitted2", delay = 4.85 }
        }
    },

    vortex =
    {
        type = "dragonBones",
        file = "Data/Art/DragonBones/battle/skill/TaiJiZhenYan/longjuanfeng.xml",
        res = "export/longjuanfeng/longjuanfeng",
        vortexParams =
        {
            velocity = math.pi / 2,
            radius = 70,
            altitude = 550,
            avatatInProbability = 1,
            seek = 5900,
            gravity = 5200,
            duration = 1.3
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 5.5 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hitDelay = { 0, 0.1, 0.2 },
    hitSequence = BattleConstants.TroopSequence.LEFT_TO_RIGHT,

    controlMultiHitByPlayer = true,

    multiHitTotal = 9,

    hitted1 =
    {
        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/TaiJiZhenYan/lusu.xml",
                        res = "export/shouji/shouji",
                        bind = false,
                        toEnvi = true,
                        hideDelay = 1.3,
                        hideDuration = 0.3,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    },
                }
            }
        },

        hitActDelaySinceEffect = 0.1,

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.FLY, params = { backDist = 50, height = 50 }, freezeDuration = 0.2, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
        },

        attackerPos = { loc = "target" }
    },

    hitted2 =
    {
        hitEffects =
        {
            troop =
            {
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK }
                }
            }
        }
    },

    preloadsForTroopsOtherSkill =
    {
        { type = "dragonBones", file = "Data/Art/DragonBones/battle/buff/stealSP/xiquduifangnuqi.xml" }
    }
}

-- 洪荒浩劫
SkillEffectTable.skill[BattleConstants.SkillId.HONG_HUANG_HAO_JIE] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/HongHuangHaoJie" }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                operations =
                {
                    { type = "moveHeight", height = 150, delay = 1.65, duration = 0.25 },
                    { type = "moveHeight", height = 0, delay = 3.2, duration = 0.15 }
                }
            }
        },
        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HongHuangHaoJie/sunjian.xml",
                res = "export/daoguang/daoguang",
                delay = 0.9,
                pos = { x = 0, y = 50 },
                height = 80,
                hideDelay = 0.5,
                hideDuration = 0.2,
                defFlipX = true,
                defFlipY = true,
                moves =
                {
                    { type = "by", pos = { x = 0, y = 800 }, duration = 0.7, ease = "DoEaseOut", easeParams = { 3 } }
                },
                events =
                {
                    { name = "hitted1" }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HongHuangHaoJie/sunjian.xml",
                res = "export/baodian/baodian",
                delay = 1,
                pos = { x = 0, y = 400 },
                height = 80,
                defFlipX = true,
                defFlipY = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HongHuangHaoJie/sunjian.xml",
                res = "export/daoguang/daoguang",
                delay = 1.25,
                pos = { x = 0, y = 50 },
                height = 80,
                hideDelay = 0.5,
                hideDuration = 0.2,
                defFlipX = true,
                defFlipY = true,
                moves =
                {
                    { type = "by", pos = { x = 0, y = 800 }, duration = 0.7, ease = "DoEaseOut", easeParams = { 3 } }
                },
                events =
                {
                    { name = "hitted1" }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HongHuangHaoJie/sunjian1.xml",
                res = "export/baodian/baodian",
                delay = 1.35,
                pos = { x = 0, y = 400 },
                height = 80,
                defFlipX = true,
                defFlipY = true,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HongHuangHaoJie/sunjian1.xml",
                res = "export/dimian1/dimian1",
                delay = 2.3,
                pos = { x = 0, y = 500 },
                side = BattleConstants.Side.ATT,
                events =
                {
                    { name = "hitted2", delay = 0.1 },
                    { name = "hitted2", delay = 0.2 }
                },
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.2 }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HongHuangHaoJie/sunjian1.xml",
                res = "export/dimian5/dimian5",
                delay = 2.3,
                pos = { x = 0, y = - 500 },
                side = BattleConstants.Side.DEF,
                events =
                {
                    { name = "hitted2", delay = 0.1 },
                    { name = "hitted2", delay = 0.2 }
                },
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 },
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.2 }
                }
            },
        },
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 3.5 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    controlMultiHitByPlayer = true,

    multiHitTotal = 4,

    hitted1 =
    {
        hitActDelaySinceEffect = 0.1,

        hitDelay = { 0, 0.15 },
        hitSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,

        attackerPos = { loc = "target", delta = { x = 0, y = - 100 } },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.BACK, params = { backDist = 25 }, freezeDuration = 0.1, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BACK, params = { backDist = 50 }, proportion = 1 }
        }
    },

    hitted2 =
    {
        hitActDelaySinceEffect = 0,

        hitDelay = { 0 },
        hitSequence = BattleConstants.TroopSequence.SYNC,

        attackerPos = { x = 0, y = 500 },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 0.5 },
            { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 1 }
        }
    }
}

-- 白虎护身
SkillEffectTable.skill[BattleConstants.SkillId.BAI_HU_HU_SHEN] =
{
    shielderForOther =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/others/shielder/fanghuzhao-bai.xml",
                    res = "export/fanghuzhao-bai/fanghuzhao-bai",
                    color = cc.c4f(126,255,80,255),
                    hideDelay = 0.6,
                    hideDuration = 0.2,
                    bind = true,
                    toEnvi = false
                }
            },
            lower =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/HongHuangHaoJie/sunjian.xml",
                    res = "export/dun/buff-dun",
                    scale = { x = 2.4, y = 1.4 },
                    hideDelay = 0.6,
                    hideDuration = 0.2,
                    bind = true,
                    toEnvi = false
                }
            }
        }
    },

    sound = "skill/BaiHuHuShen"
}

-- 奇门遁甲
SkillEffectTable.skill[BattleConstants.SkillId.QI_MEN_DUN_JIA] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/QiMenDunJia", delay = 0.8 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/QiMenDunJia/zuoci.xml",
                        res = "export/si/si",
                        delay = 1.2,
                        height = 200,
                        bind = true,
                        toEnvi = true
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/QiMenDunJia/zuoci.xml",
                        res = "export/du/du",
                        delay = 2.2,
                        height = 200,
                        bind = true,
                        toEnvi = true
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/QiMenDunJia/zuoci.xml",
                        res = "sheng/sheng",
                        delay = 3.2,
                        height = 200,
                        bind = true,
                        toEnvi = true,
                        operations =
                        {
                            { type = "sound", file = "skill/ZuoCiSheng" }
                        }
                    }
                }
            }
        }
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QiMenDunJia/zuoci.xml",
                    res = "export/leiji/leiji",
                    bind = false,
                    toEnvi = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                    }
                },
            }
        }
    },

    hitDelay = { 1.4 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitActDelaySinceEffect = 0.1,

    debuffEnemiesAfterHit = 1.0,

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 3.4 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 1 }
    },

    attackerPos = { loc = "target" },

    autoCamera = BattleConstants.SkillCameraMoveType.DISABLE
}
SkillEffectTable.skill[BattleConstants.SkillId.QI_MEN_DUN_JIA1] = SkillEffectTable.skill[BattleConstants.SkillId.QI_MEN_DUN_JIA]

-- 奇门·生
SkillEffectTable.skill[BattleConstants.SkillId.QI_MEN_SHENG] =
{
    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/QiMenDunJia/zuoci.xml",
                        res = "sheng/sheng",
                        delay = 0.5,
                        height = 200,
                        bind = true,
                        toEnvi = true,
                        operations =
                        {
                            { type = "sound", file = "skill/ZuoCiSheng" }
                        }
                    },
                }
            }
        }
    }
}
SkillEffectTable.skill[BattleConstants.SkillId.QI_MEN_SHENG1] = SkillEffectTable.skill[BattleConstants.SkillId.QI_MEN_SHENG]

-- 唯我独尊
SkillEffectTable.skill[BattleConstants.SkillId.WEI_WO_DU_ZUN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/WeiWoDuZun" }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WeiWoDuZun/yuanshu.xml",
                        res = "export/huiju/huiju",
                        delay = 0,
                        hideDelay = 1.2,
                        height = 400,
                        bind = false,
                        toEnvi = true,
                        defFlipX = true
                    },
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WeiWoDuZun/yuanshu.xml",
                        res = "export/yuxi/yuxi",
                        delay = 1.0,
                        height = 400,
                        showDuration = 0.2,
                        bind = false,
                        toEnvi = true,
                        defFlipX = true,
                        hideDelay = 0.6,
                        moves =
                        {
                            { type = "to", pos = { loc = "target" }, duration = 0.6, delay = 0.1, ease = "DoEaseIn", easeParams = { 2 } }
                        },
                        operations =
                        {
                            { type = "moveHeight", height = 500, duration = 0.4, delay = 0.1, ease = "DoEaseOut", easeParams = { 2 } },
                            { type = "moveHeight", height = 100, duration = 0.2, delay = 0.4, ease = "DoEaseIn", easeParams = { 2 } }
                        }
                    }
                }
            }
        },

        effectsOnEnemy =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/WeiWoDuZun/yuanshu.xml",
                        res = "export/shouji/shouji",
                        height = 100,
                        attFlipX = true,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE, delay = 0.2 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.4 },
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.5 }
                        }
                    }
                }
            }
        },
        effectsOnEnemyDelay = { 1.6 },
        effectsOnEnemySequence = BattleConstants.TroopSequence.SYNC,
    },

    hitDelay = { 1.6 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    attackerPos = { loc = "target" },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
    }
}

-- 玉玺护身
SkillEffectTable.skill[BattleConstants.SkillId.YU_XI_HU_SHEN] =
{
    shielder =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/others/shielder/fanghuzhao-bai.xml",
                    res = "export/fanghuzhao-bai/fanghuzhao-bai",
                    color = cc.c4f(204,153,255,255),
                    hideDelay = 0.6,
                    hideDuration = 0.2,
                    bind = true,
                    toEnvi = false
                }
            }
        }
    }
}

-- 敲山震虎
SkillEffectTable.skill[BattleConstants.SkillId.QIAO_SHAN_ZHEN_HU] =
{
    [1] =
    {
        releaseType = BattleConstants.SkillReleaseType.MOVE,

        operations =
        {
            { type = "sound", file = "skill/QiaoShanZhenHu_1" }
        },

        moveAfterSkilling =
        {
            duration = 0.2,
        },

        ---------------------------------------

        release =
        {
            minDuration = 3.2,
            effectsOnMe =
            {
                hero =
                {
                    upper =
                    {
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/QiaoShanZhenHu/qiaoshanzhenhu3.xml",
                            res = "export/xuli/xuli",
                            height = 80,
                            bind = false,
                            toEnvi = true
                        }
                    },
                    lower =
                    {
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/QiaoShanZhenHu/qiaoshanzhenhu1.xml",
                            res = "export/export/xuli/xuli",
                            delay = 0.5,
                            bind = false,
                            toEnvi = true,
                            operations =
                            {
                                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                            },
                            events =
                            {
                                { name = "EVOLVE" }
                            }
                        }
                    }
                }
            },

            heroMoves =
            {
                { type = "to", pos = { loc = "target", delta = { x = 0, y = 0 } }, duration = 0.55, delay = 0.85, jump = 300, action = false }
            },
        },

        buffFriendActRunWithEffect = false,
        buffFriendActDelay = { 1.7 },
        buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

        hitEffects =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/QiaoShanZhenHu/qiaoshanzhenhu1.xml",
                        res = "export/shoujidilie/shoujidilie",
                        bind = false,
                        toEnvi = false,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    },
                }
            }
        },

        hitDelay = { 1.4 },
        hitSequence = BattleConstants.TroopSequence.SYNC,

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
        },

        autoCamera = BattleConstants.SkillCameraMoveType.DISABLE
    },

    [2] =
    {
        releaseType = BattleConstants.SkillReleaseType.MOVE,

        moveAfterSkilling =
        {
            duration = 0.2,
        },

        operations =
        {
            { type = "sound", file = "skill/QiaoShanZhenHu_2" }
        },

        ---------------------------------------

        prepare =
        {
            heroMoves =
            {
                { type = "to", pos = { x = 0, y = - 100 }, duration = 0.1, action = false }
            }
        },

        release =
        {
            effectsOnMe =
            {
                hero =
                {
                    upper =
                    {
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/QiaoShanZhenHu/qiaoshanzhenhu3.xml",
                            res = "export/xuli/xuli",
                            height = 80,
                            bind = false,
                            toEnvi = true
                        },
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/QiaoShanZhenHu/qiaoshanzhenhu2.xml",
                            res = "export/guangquan/guangquan",
                            delay = 1.1,
                            pos = { x = 0, y = - 50 },
                            height = 80,
                            bind = true,
                            toEnvi = false,
                            side = BattleConstants.Side.DEF
                        },
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/QiaoShanZhenHu/qiaoshanzhenhu2.xml",
                            res = "export/shexian/shexian",
                            delay = 1.1,
                            pos = { x = 0, y = - 60 },
                            height = 80,
                            bind = true,
                            toEnvi = true,
                            side = BattleConstants.Side.DEF,
                            events =
                            {
                                { name = "ROTATE_LIGHT_WAVE" }
                            }
                        }
                    },
                    lower =
                    {
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/QiaoShanZhenHu/qiaoshanzhenhu2.xml",
                            res = "export/xulibaofa/xulibaofa",
                            delay = 0.5,
                            bind = false,
                            toEnvi = true,
                            operations =
                            {
                                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                            },
                            events =
                            {
                                { name = "EVOLVE" }
                            }
                        },
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/QiaoShanZhenHu/qiaoshanzhenhu2.xml",
                            res = "export/guangquan/guangquan",
                            delay = 1.1,
                            pos = { x = 0, y = 50 },
                            height = 80,
                            bind = true,
                            toEnvi = false,
                            side = BattleConstants.Side.ATT
                        },
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/QiaoShanZhenHu/qiaoshanzhenhu2.xml",
                            res = "export/shexian/shexian",
                            delay = 1.1,
                            pos = { x = 0, y = 40 },
                            height = 80,
                            bind = true,
                            toEnvi = false,
                            side = BattleConstants.Side.ATT,
                            events =
                            {
                                { name = "ROTATE_LIGHT_WAVE" }
                            }
                        }
                    }
                }
            },

            effectsInSky =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QiaoShanZhenHu/qiaoshanzhenhu2.xml",
                    res = "export/baodian/baodian",
                    delay = 1.3,
                    pos = { loc = "target", delta = { x = - 150, y = - 50 } },
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QiaoShanZhenHu/qiaoshanzhenhu2.xml",
                    res = "export/baodian/baodian",
                    delay = 1.5,
                    pos = { loc = "target", delta = { x = - 0, y = 50 } },
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/QiaoShanZhenHu/qiaoshanzhenhu2.xml",
                    res = "export/baodian/baodian",
                    delay = 1.7,
                    pos = { loc = "target", delta = { x = 150, y = - 50 } },
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                    }
                }
            }
        },

        hitDelay = { 1.4 },
        hitSequence = BattleConstants.TroopSequence.SYNC,

        multiHitTotal = 5,
        multiHitDelays = { 0, 0.1, 0.2, 0.3, 0.4, 0.5 },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.CHAOS, proportion = 1 }
        },

        autoCamera = BattleConstants.SkillCameraMoveType.DISABLE
    }
}

-- 猛虎咆哮
SkillEffectTable.skill[BattleConstants.SkillId.MENG_HU_PAO_XIAO] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.QIAO_SHAN_ZHEN_HU])
SkillEffectTable.skill[BattleConstants.SkillId.MENG_HU_PAO_XIAO][1].useSkillAction = true
SkillEffectTable.skill[BattleConstants.SkillId.MENG_HU_PAO_XIAO][2].useSkillAction = true

-- 玄甲战狼
SkillEffectTable.skill[BattleConstants.SkillId.XUAN_JIA_ZHAN_LANG] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.HUO_LONG_CHU_SHUI])

-- 玄甲战狼2(拓展)
SkillEffectTable.skill[BattleConstants.SkillId.XUAN_JIA_ZHAN_LANG2] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.XUAN_JIA_ZHAN_LANG])

-- 风驰电掣
SkillEffectTable.skill[BattleConstants.SkillId.FENG_CHI_DIAN_CHE] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/FengChiDianChe", delay = 0.5 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = - 320 } }, duration = 0.1, action = false }
        }
    },

    shoot1 =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/FengChiDianChe/xiahouyuan1.xml",
                    res = "export/1jian/1jian",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = false,
                    toEnvi = false,
                    attFlipX = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                    },
                    events =
                    {
                        { name = "hitted1", delay = 0.1 }
                    }
                },
            }
        }
    },
    shoot2 =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/FengChiDianChe/xiahouyuan1.xml",
                    res = "export/2jian/2jiansucai",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = false,
                    toEnvi = false,
                    attFlipX = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                    },
                    events =
                    {
                        { name = "hitted1", delay = 0.1 }
                    }
                },
            }
        }
    },
    shoot3 =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/FengChiDianChe/xiahouyuan1.xml",
                    res = "export/3jian/1jian",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = false,
                    toEnvi = false,
                    attFlipX = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE }
                    },
                    events =
                    {
                        { name = "hitted1", delay = 0.1 }
                    }
                }
            }
        }
    },
    shoot4 =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/FengChiDianChe/xiahouyuan2.xml",
                    res = "export/zhongji/zhongji",
                    height = BattleConfig.Troop.TROOP_HEIGHT,
                    bind = false,
                    toEnvi = false,
                    attFlipX = true,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    },
                    events =
                    {
                        { name = "hitted2", delay = 0.1 }
                    }
                },
            }
        }
    },

    mount =
    {
        [BattleConstants.Side.ATT] =
        {
            type = "action",
            file = "Data/Art/Action/role/hero/xiahouyuan_mount.action",
            res = "shou_1"
        },
        [BattleConstants.Side.DEF] =
        {
            type = "action",
            file = "Data/Art/Action/role/hero/xiahouyuan_mount.action",
            res = "shou_5"
        }
    },

    controlMultiHitByPlayer = true,

    multiHitTotal = 4,

    attackerPos = { loc = "target" },

    hitted1 =
    {
        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.3 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BACK, proportion = 0.5 },
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
        }
    },

    hitted2 =
    {
        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.FLY, proportion = 0.5 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
        }
    }
}

-- 风雷箭
SkillEffectTable.skill[BattleConstants.SkillId.FENG_LEI_JIAN] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    useSkillAction = true,

    release =
    {
        events =
        {
            { name = "SHOOT", delay = 0.1 }
        }
    },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, proportion = 0.5 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BACK, proportion = 0.5 }
    }
}

-- 天惊地动
SkillEffectTable.skill[BattleConstants.SkillId.TIAN_JING_DI_DONG] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    prepare =
    {
        minDuration = 0.6,

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianJingDiDong/qizhi.xml",
                res = "export/qizi/qizhi",
                pos = { loc = "target", delta = { x = 210, y = - 30 } },
                delay = 0,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                    { type = "sound", file = "skill/TianJingDiDong_1" }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianJingDiDong/qizhi.xml",
                res = "export/qizi/qizhi",
                pos = { loc = "target", delta = { x = 70, y = 20 } },
                delay = 0.15,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                    { type = "sound", file = "skill/TianJingDiDong_1" }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianJingDiDong/qizhi.xml",
                res = "export/qizi/qizhi",
                pos = { loc = "target", delta = { x = - 70, y = 0 } },
                delay = 0.3,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                    { type = "sound", file = "skill/TianJingDiDong_1" }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianJingDiDong/qizhi.xml",
                res = "export/qizi/qizhi",
                pos = { loc = "target", delta = { x = - 210, y = - 10 } },
                delay = 0.45,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                    { type = "sound", file = "skill/TianJingDiDong_1" }
                }
            }
        }
    },

    hitEffects =
    {
        troop =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/TianJingDiDong/zhuazi.xml",
                    res = "export/zhua5/zhua5",
                    pos = { x = 0, y = - 50 },
                    bind = false,
                    toEnvi = true,
                    side = BattleConstants.Side.ATT,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                        { type = "sound", file = "skill/TianJingDiDong_2" }
                    },
                    events =
                    {
                        { name = "PULL_TROOP", delay = 0.5 }
                    }
                },
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/TianJingDiDong/zhuazi.xml",
                    res = "export/zhua1/zhuazi1",
                    pos = { x = 0, y = 50 },
                    bind = false,
                    toEnvi = true,
                    side = BattleConstants.Side.DEF,
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                        { type = "sound", file = "skill/TianJingDiDong_2" }
                    },
                    events =
                    {
                        { name = "PULL_TROOP", delay = 0.5 }
                    }
                }
            }
        }
    },

    hitDelay = { 0.5, 0.65, 0.8 },
    hitSequence = BattleConstants.TroopSequence.COLOMN_CW,

    hitActDelaySinceEffect = 0.65,

    controlMultiHitByPlayer = false,

    multiHitTotal = 6,
    multiHitDelays = { 0, 0.1, 0.2, 0.3, 0.5, 0.6 },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 1 }
    }
}
SkillEffectTable.skill[BattleConstants.SkillId.TIAN_JING_DI_DONG1] = SkillEffectTable.skill[BattleConstants.SkillId.TIAN_JING_DI_DONG]

-- 瞒天过海
SkillEffectTable.skill[BattleConstants.SkillId.MAN_TIAN_GUO_HAI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    useSkillAction = true,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianJingDiDong/qizhi.xml",
                res = "export/qizi/qizhi",
                pos = { loc = "target", delta = { x = 210, y = - 30 } },
                delay = 0.5,
                hideDelay = 0.8,
                hideDuration = 0.3,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                    { type = "sound", file = "skill/TianJingDiDong_1" }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianJingDiDong/qizhi.xml",
                res = "export/qizi/qizhi",
                pos = { loc = "target", delta = { x = 70, y = 20 } },
                delay = 0.65,
                hideDelay = 0.8,
                hideDuration = 0.3,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                    { type = "sound", file = "skill/TianJingDiDong_1" }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianJingDiDong/qizhi.xml",
                res = "export/qizi/qizhi",
                pos = { loc = "target", delta = { x = - 70, y = 0 } },
                delay = 0.8,
                hideDelay = 0.8,
                hideDuration = 0.3,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                    { type = "sound", file = "skill/TianJingDiDong_1" }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TianJingDiDong/qizhi.xml",
                res = "export/qizi/qizhi",
                pos = { loc = "target", delta = { x = - 210, y = - 10 } },
                delay = 0.95,
                hideDelay = 0.8,
                hideDuration = 0.3,
                operations =
                {
                    { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG },
                    { type = "sound", file = "skill/TianJingDiDong_1" }
                }
            }
        }
    },

    hitDelay = { 0.5, 0.7, 0.9 },
    hitSequence = BattleConstants.TroopSequence.RIGHT_TO_LEFT,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 0.3 },
        { animation = BattleConstants.DieAnimation.CHAOS, proportion = 1 }
    }
}
SkillEffectTable.skill[BattleConstants.SkillId.MAN_TIAN_GUO_HAI1] = SkillEffectTable.skill[BattleConstants.SkillId.MAN_TIAN_GUO_HAI]

-- 天狗吞日
SkillEffectTable.skill[BattleConstants.SkillId.TIAN_GOU_TUN_RI] =
{
    useSkillAction = true,

    release =
    {
        operations =
        {
            { type = "playDarkness", delay = 0.1, duration = 1 }
        }
    },

    hitDelay = { 1.3 },
    hitSequence = BattleConstants.TroopSequence.SYNC,
}
SkillEffectTable.skill[BattleConstants.SkillId.TIAN_GOU_TUN_RI1] = SkillEffectTable.skill[BattleConstants.SkillId.TIAN_GOU_TUN_RI]

-- 呼风唤雨
SkillEffectTable.skill[BattleConstants.SkillId.HU_FENG_HUAN_YU] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
        },
        events =
        {
            { name = "CHANGE_SPACE", delay = 0.1 }
        }
    },

    release =
    {
        events =
        {
            { name = "CAST_EIGHT_DIAGRAMS_SKILL", delay = 0 }
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,
}

-- 风后八阵
SkillEffectTable.skill[BattleConstants.SkillId.FENG_HOU_BA_ZHEN] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    useSkillAction = true,

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    prepare =
    {
        heroMoves =
        {
            { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
        }
    },

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/TaiYiShengFeng/taiyishengfeng.xml",
                        res = "export/shi_fa/shi_fa",
                        height = 60,
                        bind = true,
                        toEnvi = true
                    }
                }
            }
        },

        effectsInSky =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TaiYiShengFeng/taiyishengfeng.xml",
                res = "export/long_juan_feng/long_juan_feng",
                delay = 0.9,
                hideDelay = 1.85,
                hideDuration = 0.3,
                pos = { loc = 11, delta = { x = 150, y = - 50 } },
                moves =
                {
                    { type = "by", pos = { x = 50, y = 500 }, duration = 2.15 }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TaiYiShengFeng/taiyishengfeng.xml",
                res = "export/long_juan_feng/long_juan_feng",
                delay = 0.9 + 0.03,
                hideDelay = 1.85,
                hideDuration = 0.3,
                pos = { loc = 11, delta = { x = 50, y = - 100 } },
                moves =
                {
                    { type = "by", pos = { x = 0, y = 500 }, duration = 2.15 }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TaiYiShengFeng/taiyishengfeng.xml",
                res = "export/long_juan_feng/long_juan_feng",
                delay = 0.9 + 0.06,
                hideDelay = 1.85,
                hideDuration = 0.3,
                pos = { loc = 11, delta = { x = - 50, y = - 100 } },
                moves =
                {
                    { type = "by", pos = { x = 0, y = 500 }, duration = 2.15 }
                }
            },
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/TaiYiShengFeng/taiyishengfeng.xml",
                res = "export/long_juan_feng/long_juan_feng",
                delay = 0.9 + 0.09,
                hideDelay = 1.85,
                hideDuration = 0.3,
                pos = { loc = 11, delta = { x = - 150, y = - 50 } },
                moves =
                {
                    { type = "by", pos = { x = - 50, y = 500 }, duration = 2.15 }
                }
            },
        },
        
        events =
        {
            { name = "CAST_EIGHT_DIAGRAMS_SKILLS", delay = 0 }
        }
    },

    hitEffects =
    {
        troop =
        {
            operations =
            {
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.1 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.2 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.3 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.4 },
                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.WEAK, delay = 0.5 }
            }
        }
    },

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1.6, 1.65, 1.7 },
    buffFriendActSequence = BattleConstants.TroopSequence.LEFT_TO_RIGHT,

    hitDelay = { 1.06, 1.03, 1.0, 1.76, 1.73, 1.7 },
    hitSequence = BattleConstants.TroopSequence.FIXED,

    multiHitTotal = 6,
    multiHitDelays = { 0, 0.1, 0.2, 0.3, 0.4, 0.5 },

    attackerPos = { loc = "target", delta = { x = 0, y = - 100 } },

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.BACK, params = { backDist = 20 }, proportion = 0.2 }
    },
}

-- 呼风唤雨_八卦
SkillEffectTable.eightDiagrams =
{
    evolve =
    {
        lower =
        {
            {
                type = "dragonBones",
                file = "Data/Art/DragonBones/battle/skill/HuFengHuanYu/zhugeliang.xml",
                res = "bagua/bagua",
                bind = true,
                toEnvi = true,
                showDuration = 0.2,
                hideDelay = 0.8,
                hideDuration = 0.4
            }
        }
    },

    common =
    {
        releaseType = BattleConstants.SkillReleaseType.MOVE,

        moveAfterSkilling =
        {
            duration = 0.2,
        },

        prepare =
        {
            heroMoves =
            {
                { type = "to", pos = { x = 0, y = 0 }, duration = 0.1, action = false }
            }
        },

        release =
        {
            events =
            {
                { name = "EVOLVE_EIGHT_DIAGRAMS" }
            },
        }
    },

    [0] =
    {
        release =
        {
            effectsOnEnemy =
            {
                troop =
                {
                    upper =
                    {
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/HuangTianZhenNu/huangtianzhennu.xml",
                            res = "export/shou_ji/shou_ji",
                            delay = 0,
                            height = BattleConfig.Troop.TROOP_HEIGHT,
                            bind = false,
                            toEnvi = false,
                            pos = { x = { - 50, 50 }, y = { - 50, 50 } },
                            operations =
                            {
                                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                                { type = "sound", file = "skill/HuangTianZhengNu" }
                            },
                        },
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/HuangTianZhenNu/huangtianzhennu.xml",
                            res = "export/shou_ji/shou_ji",
                            delay = 0.3,
                            height = BattleConfig.Troop.TROOP_HEIGHT,
                            bind = false,
                            toEnvi = false,
                            pos = { x = { - 50, 50 }, y = { - 50, 50 } },
                            operations =
                            {
                                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                                { type = "sound", file = "skill/HuangTianZhengNu" }
                            },
                        },
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/HuangTianZhenNu/huangtianzhennu.xml",
                            res = "export/shou_ji/shou_ji",
                            delay = 0.6,
                            height = BattleConfig.Troop.TROOP_HEIGHT,
                            bind = false,
                            toEnvi = false,
                            pos = { x = { - 50, 50 }, y = { - 50, 50 } },
                            operations =
                            {
                                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.MIDDLE },
                                { type = "sound", file = "skill/HuangTianZhengNu" }
                            },
                        }
                    }
                }
            },

            effectsOnEnemyDelay = { 0.5, 0.7, 0.9 },
            effectsOnEnemySequence = BattleConstants.TroopSequence.COLOMN_CW,

            events =
            {
                { name = "hitted", delay = 0.5 },
                { name = "hitted", delay = 0.8 },
                { name = "hitted", delay = 1.1 }
            }
        },

        hitDelay = { 0, 0.2, 0.4 },
        hitSequence = BattleConstants.TroopSequence.COLOMN_CW,

        attackerPos = { loc = "target" },

        controlMultiHitByPlayer = true,

        multiHitTotal = 3,
        multiHitDelays = { 0, 0.3, 0.6 },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.NONE, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 }
        },

        hitted =
        { }
    },

    [1] =
    {
        release =
        {
            effectsOnFriend =
            {
                troop =
                {
                    upper =
                    {
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/LeiDongTianDi/leidongtiandi.xml",
                            res = "shifa/shifa",
                            height = 90,
                            bind = true,
                            toEnvi = true,
                            defFlipX = true
                        }
                    }
                }
            },

            effectsOnFriendDelay = { 0.5, 0.7, 0.9 },
            effectsOnFriendSequence = BattleConstants.TroopSequence.COLOMN_CW,
        },

        buffFriendActDelay = { 0.9, 1.1, 1.3 },
        buffFriendActSequence = BattleConstants.TroopSequence.COLOMN_CW
    },

    [2] =
    {
        release =
        {
            effectsOnFriend =
            {
                troop =
                {
                    upper =
                    {
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/HanYueSuiYan/hanyuesuishi.xml",
                            res = "export/shouji1/shouji1",
                            bind = false,
                            toEnvi = false,
                            hideDelay = 0.5,
                            hideDuration = 0.3,
                            operations =
                            {
                                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                            }
                        }
                    }
                }
            },

            effectsOnFriendDelay = { 0.5, 0.7, 0.9 },
            effectsOnFriendSequence = BattleConstants.TroopSequence.COLOMN_CW,
        },

        buffFriendActRunWithEffect = false,
        buffFriendActDelay = { 1.0, 1.2, 1.4 },
        buffFriendActSequence = BattleConstants.TroopSequence.COLOMN_CW
    },

    [3] =
    {
        release =
        {
            minDuration = 2.5,

            effectsOnFriend =
            {
                troop =
                {
                    upper =
                    {
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/FengJuanCanYun/sunquan.xml",
                            res = "export/longjuanfeng/longjuanfeng",
                            pos = { x = 0, y = 0 },
                            scale = 0.6,
                            hideDelay = 1.7,
                            hideDuration = 0.3
                        }
                    }
                }
            },
            effectsOnFriendDelay = { 0.5, 0.7, 0.9 },
            effectsOnFriendSequence = BattleConstants.TroopSequence.COLOMN_CW,
        },

        buffFriendActRunWithEffect = false,
        buffFriendActDelay = { 1.5, 1.7, 1.9 },
        buffFriendActSequence = BattleConstants.TroopSequence.COLOMN_CW
    },

    [4] =
    {
        release =
        {
            effectsOnEnemy =
            {
                troop =
                {
                    upper =
                    {
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                            res = "shouji/shouji",
                            bind = false
                        },
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                            res = "jian/jian",
                            bind = false,
                            toEnvi = false,
                            attFlipX = true,
                            operations =
                            {
                                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                            }
                        }
                    },
                    lower =
                    {
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/YinYangMieHun/yinyangmiehun.xml",
                            res = "dilie/dilie",
                            delay = 0.1
                        }
                    }
                }
            },

            effectsOnEnemyDelay = { 0.5, 0.7, 0.9 },
            effectsOnEnemySequence = BattleConstants.TroopSequence.FRONT_TO_BACK,
        },

        hitDelay = { 0.6, 0.8, 1.0 },
        hitSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,
    },

    [5] =
    {
        release =
        {
            effectsOnEnemy =
            {
                troop =
                {
                    upper =
                    {
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/YinHunChongTian/yinhunchongtian.xml",
                            res = "export/shouji/shouji",
                            delay = 0.15,
                            bind = false,
                            toEnvi = false,
                            attFlipX = true,
                            operations =
                            {
                                { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.1 }
                            }
                        },
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/YinHunChongTian/yinhunchongtian.xml",
                            res = "shouji/xiao-shouji",
                            delay = 0.5,
                            bind = false
                        }
                    },
                    lower =
                    {
                        {
                            type = "dragonBones",
                            file = "Data/Art/DragonBones/battle/skill/YinHunChongTian/yinhunchongtian.xml",
                            res = "export/shouji-di/shouji-di",
                            delay = 0.2,
                            bind = false
                        }
                    }
                }
            },

            effectsOnEnemyDelay = { 0.5, 0.7, 0.9 },
            effectsOnEnemySequence = BattleConstants.TroopSequence.FRONT_TO_BACK,
        },

        hitDelay = { 0.6, 0.8, 1.0 },
        hitSequence = BattleConstants.TroopSequence.FRONT_TO_BACK,
    },

    [6] =
    {
        release =
        {
            effectsInSky =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/XingHuoLiaoYuan/xinghuoliaoyuan.xml",
                    res = "export/PNG.shou_ji/png.shou_ji",
                    delay = 0.5,
                    pos = { loc = 11, delta = { x = 0, y = 150 } },
                    operations =
                    {
                        { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.05 }
                    }
                }
            }
        },

        hitDelay = { 0.5 },
        hitSequence = BattleConstants.TroopSequence.SYNC,

        attackerPos = { loc = 11, delta = { x = 0, y = 150 } },

        hittedParams =
        {
            { animation = BattleConstants.HittedAnimation.FLY, params = { backDist = 150, height = 80 }, proportion = 1 }
        },
        dieParams =
        {
            { animation = BattleConstants.DieAnimation.CHAOS, proportion = 0.5 },
            { animation = BattleConstants.DieAnimation.ESCAPE, proportion = 1 }
        },
    },

    [7] =
    {
        release =
        {
            events =
            {
                { name = "CREATE_VORTEXES", delay = 0.5 },
                { name = "hitted", delay = 0.6 + 0.0 },
                { name = "hitted", delay = 0.6 + 0.05 },
                { name = "hitted", delay = 0.6 + 0.15 },
                { name = "hitted", delay = 0.6 + 0.25 },
                { name = "hitted", delay = 0.6 + 0.3 },
                { name = "hitted", delay = 0.6 + 0.35 },
                { name = "hitted", delay = 0.6 + 0.4 },
                { name = "hitted", delay = 0.6 + 0.45 }
            }
        },

        vortex =
        {
            type = "dragonBones",
            file = "Data/Art/DragonBones/battle/skill/HaiXiaoFengJuan/haixiaofengjuan.xml",
            res = "export/shouji/shouji",
            vortexParams =
            {
                velocity = 2 * math.pi,
                radius = 40,
                altitude = 800,
                avatatInProbability = 0.3,
                seek = 3000,
                gravity = 2000,
                duration = 1.4
            }
        },

        controlMultiHitByPlayer = true,

        multiHitTotal = 8,

        hitDelay = { 0, 0.1, 0.2 },
        hitSequence = BattleConstants.TroopSequence.LEFT_TO_RIGHT,

        hitted = { }
    }
}

-- 烈火轰雷
SkillEffectTable.skill[BattleConstants.SkillId.LIE_HUO_HONG_LEI] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    operations =
    {
        { type = "sound", file = "skill/BiYueXiuHua", delay = 0.1 }
    },

    moveAfterSkilling =
    {
        duration = 0.2,
    },

    ---------------------------------------

    release =
    {
        -- camera =
        -- {
        --     { type = "focus", to = BattleConfig.Camera.SKILL_FOCUS_SIDE_POS, scale = 1.5, delay = 0.1 },
        -- },

        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = 220 } }, duration = 1.2, jump = 200, action = false }
        },

        effectsOnMe =
        {
            hero =
            {
                lower =
                {
                    {
                        type = "dragonBones",
                        file = "Data/Art/DragonBones/battle/skill/LieHuoHongLei/LieHuoHongLei_zhurong.xml",
                        res = "shouji/shouji",
                        pos = { x = 0, y = 0 },
                        bind = false,
                        toEnvi = true,
                        scale = 1.8,
                        delay = 1.2,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        }
                    },
                }
            }
        }
    },

    hitDelay = { 1.5 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects =
    {
        hero =
        {
            upper =
            {
                {
                    type = "dragonBones",
                    file = "Data/Art/DragonBones/battle/skill/DiDongShanYao/didongshanyao.xml",
                    res = "huo/huo",
                    bind = false,
                    -- operations =
                    -- {
                    --     { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                    -- }
                },
            },
        },


    },
    hitActDelaySinceEffect = 0,

    buffFriendActRunWithEffect = false,
    buffFriendActDelay = { 1.7 },
    buffFriendActSequence = BattleConstants.TroopSequence.SYNC,

    hittedParams =
    {
        { animation = BattleConstants.HittedAnimation.FLY, params = { backDist = 150, height = 80 }, proportion = 1 },
    },
    dieParams =
    {
        { animation = BattleConstants.DieAnimation.BOUNCE, proportion = 1 },
    },
}

-- 归灵秘印
SkillEffectTable.skill[BattleConstants.SkillId.GUI_LING_MI_YING] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.1,
    },

    release =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = 0 } }, duration = 0.1, action = false }
        },

        effectsOnMe =
        {
            hero =
            {
                lower =
                {
                    {
                        type = "action",
                        file = "Data/Art/Action/effect/skill/car/guilingmiying.action",
                        res = "skill",
                        pos = { x = -30, y = 100 },
                        bind = true,
                        toEnvi = true,
                        scale = 1.5,
                        delay = 0.7,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        },
                        side = BattleConstants.Side.ATT,
                    },
                    {
                        type = "action",
                        file = "Data/Art/Action/effect/skill/car/guilingmiying.action",
                        res = "skill",
                        pos = { x = -30, y = 0 },
                        bind = true,
                        toEnvi = true,
                        scale = 1.5,
                        delay = 0.7,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG }
                        },
                        side = BattleConstants.Side.DEF,
                    },
                }
            }
        }
    },

    hitDelay = { 1.0 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects ={},

    hitActDelaySinceEffect = 0,

    hittedParams ={},
    dieParams ={},
}

-- 归灵秘印2(拓展)
SkillEffectTable.skill[BattleConstants.SkillId.GUI_LING_MI_YING2] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.GUI_LING_MI_YING])

-- 虎破千穹
SkillEffectTable.skill[BattleConstants.SkillId.HU_PO_QIAN_QIONG] =
{
    releaseType = BattleConstants.SkillReleaseType.MOVE,

    moveAfterSkilling =
    {
        duration = 0.1,
    },

    release =
    {
        heroMoves =
        {
            { type = "to", pos = { loc = "target", delta = { x = 0, y = 0 } }, duration = 0.1, action = false }
        },

        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "action",
                        file = "Data/Art/Action/effect/skill/car/hupoqianqiong.action",
                        res = "skill_1",
                        pos = { x = -50, y = 300 },
                        bind = true,
                        toEnvi = true,
                        -- scale = 1.5,
                        delay = 0.4,
                        side = BattleConstants.Side.ATT,
                    },
                    {
                        type = "action",
                        file = "Data/Art/Action/effect/skill/car/hupoqianqiong.action",
                        res = "skill_5",
                        pos = { x = 0, y = -250 },
                        bind = true,
                        toEnvi = true,
                        -- scale = 1.5,
                        delay = 0.4,
                        side = BattleConstants.Side.DEF,
                    },
                }
            }
        }
    },

    hitDelay = { 0.8 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects ={},

    hitActDelaySinceEffect = 0,

    hittedParams ={},
    dieParams ={},
}

-- 虎破千穹2(拓展)
SkillEffectTable.skill[BattleConstants.SkillId.HU_PO_QIAN_QIONG2] = table.deepCopy(SkillEffectTable.skill[BattleConstants.SkillId.HU_PO_QIAN_QIONG])

-- 悬壶济世
SkillEffectTable.skill[BattleConstants.SkillId.XUAN_HU_JI_SHI] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    release =
    {
        effectsOnMe =
        {
            hero =
            {
                upper =
                {
                    {
                        type = "action",
                        file = "Data/Art/Action/effect/skill/hero/xuanhujishi.action",
                        res = "shuyexuanzhuan",
                        pos = { x = -100, y = 130 },
                        delay = 0.3,
                        scale = 1.67,
                        bind = true,
                        toEnvi = false,
                    },
                    {
                        type = "action",
                        file = "Data/Art/Action/effect/skill/hero/xuanhujishi.action",
                        res = "guangzhushangsheng",
                        pos = { x = -230, y = 280 },
                        delay = 1.4,
                        scale = 1.67,
                        bind = true,
                        toEnvi = false,
                    },
                }
            }
        },
    },

    hitDelay = { 0 },
    hitSequence = BattleConstants.TroopSequence.SYNC,

    hitEffects ={},

    hitActDelaySinceEffect = 0,

    hittedParams ={},
    dieParams ={},
}

-- 复活(华佗技能)
SkillEffectTable.skill[BattleConstants.SkillId.REVIVE] =
{
    releaseType = BattleConstants.SkillReleaseType.IN_PLACE,

    release =
    {
        effectsOnMe =
        {
            troop =
            {
                upper =
                {
                    {
                        type = "action",
                        file = "Data/Art/Action/effect/skill/hero/xuanhujishi.action",
                        res = "revive",
                        pos = { x = -120 , y = 250 },
                        delay = 0.1,
                        bind = true,
                        toEnvi = false,
                        scale = 1.67,
                        operations =
                        {
                            { type = "shakeScreen", amplitude = BattleConstants.ShakeScreenAmplitude.STRONG, delay = 0.4 },
                        },
                        events =
                        {
                            { name = "REVIVE", delay = 0.6 }
                        }
                    }
                }
            }
        }
    },
}


local function Merge(dest, src)
    for key, value in pairs(src) do
        if "table" == type(value) then
            if nil ~= dest[key] then
                if 1 == table.keys(value)[1] then
                    -- is array
                    table.mergeArray(dest[key], value)
                else
                    Merge(dest[key], value)
                end
            else
                dest[key] = value
            end
        else
            if nil == dest[key] then
                dest[key] = value
            end
        end
    end
end
for i = 0, 7 do
    Merge(SkillEffectTable.eightDiagrams[i], SkillEffectTable.eightDiagrams.common)
end

function SkillEffectTable.Patch()
    local function Traversal(config, handler)
        for _, cfg in pairs(config) do
            if "table" == type(cfg) then
                if not handler(cfg) then
                    Traversal(cfg, handler)
                end
            end
        end
    end

    Traversal(SkillEffectTable.skill[BattleConstants.SkillId.TIAN_XIA_WU_SHUANG], function(config)
        if "Data/Art/DragonBones/battle/skill/TianXiaWuShuang/tianxiawushuang.xml" == config.file then
            if false and ProductLine.UseMainland then
                config.color = cc.c4b(255, 0, 0, 255)
            else
                config.color = cc.c4b(210, 0, 255, 255)
            end
            return true
        end

        return false
    end )
end