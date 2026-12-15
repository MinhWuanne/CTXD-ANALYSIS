BattleCls = BattleCls or {}

BattleCls.CEventDispatcher          = require "src.app.battle.utils.EventDispatcher"

BattleCls.CBattleWolfNodePool       = require "src.app.battle.resManager.BattleWolfNodePool"

BattleCls.CBattleCamera             = require "src.app.battle.display.BattleCamera"

BattleCls.CState                    = require "src.app.battle.utils.fsm.State"
BattleCls.CStateMachine             = require "src.app.battle.utils.fsm.StateMachine"

BattleCls.CAvatarProxy              = require "src.app.battle.display.battlefieldDisplay.avatar.avatarProxy.DispAvatarProxy"
BattleCls.CDispAvatarNoActionProxy  = require "src.app.battle.display.battlefieldDisplay.avatar.avatarProxy.DispAvatarNoActionProxy"
BattleCls.CDispAvatarVortexedProxy  = require "src.app.battle.display.battlefieldDisplay.avatar.avatarProxy.DispAvatarVortexedProxy"
BattleCls.CDispAvatarAbsorbedProxy  = require "src.app.battle.display.battlefieldDisplay.avatar.avatarProxy.DispAvatarAbsorbedProxy"

BattleCls.CVehicle                  = require "src.app.battle.utils.steering.Vehicle"
BattleCls.CSteering                 = require "src.app.battle.utils.steering.Steering"
BattleCls.CSteeringSeek             = require "src.app.battle.utils.steering.behavior.SteeringSeek"
BattleCls.CSteeringArrive           = require "src.app.battle.utils.steering.behavior.SteeringArrive"
BattleCls.CSteeringFlee             = require "src.app.battle.utils.steering.behavior.SteeringFlee"
BattleCls.CSteeringGravity          = require "src.app.battle.utils.steering.behavior.SteeringGravity"

BattleCls.CBattle                   = require "src.app.battle.data.Battle"
BattleCls.CTroop                    = require "src.app.battle.data.Troop"
BattleCls.CArmyInQueue              = require "src.app.battle.data.ArmyInQueue"

BattleCls.CActBase                  = require "src.app.battle.scheduler.action.ActBase"
BattleCls.CActSkill                 = require "src.app.battle.scheduler.action.ActSkill"
BattleCls.CActSP                    = require "src.app.battle.scheduler.action.ActSP"
BattleCls.CActHurt                  = require "src.app.battle.scheduler.action.ActHurt"
BattleCls.CActRecover               = require "src.app.battle.scheduler.action.ActRecover"
BattleCls.CActModifyHPMax           = require "src.app.battle.scheduler.action.ActModifyHPMax" 
BattleCls.CActHitBack               = require "src.app.battle.scheduler.action.ActHitBack"
BattleCls.CActDodge                 = require "src.app.battle.scheduler.action.ActDodge"
BattleCls.CActGemDamage             = require "src.app.battle.scheduler.action.ActGemDamage"
BattleCls.CActEvade                 = require "src.app.battle.scheduler.action.ActEvade"
BattleCls.CActMiss                  = require "src.app.battle.scheduler.action.ActMiss"
BattleCls.CActDie                   = require "src.app.battle.scheduler.action.ActDie"
BattleCls.CActAddBuff               = require "src.app.battle.scheduler.action.ActAddBuff"
BattleCls.CActRemoveBuff            = require "src.app.battle.scheduler.action.ActRemoveBuff"
BattleCls.CActModifyBuff            = require "src.app.battle.scheduler.action.ActModifyBuff" 
BattleCls.CActSolo                  = require "src.app.battle.scheduler.action.ActSolo"
BattleCls.CActBattleStart           = require "src.app.battle.scheduler.action.ActBattleStart"
BattleCls.CActBattleNext            = require "src.app.battle.scheduler.action.ActBattleNext"
BattleCls.CActBattleEnd             = require "src.app.battle.scheduler.action.ActBattleEnd"
BattleCls.CActSectionStart          = require "src.app.battle.scheduler.action.ActSectionStart"
BattleCls.CActSectionNext           = require "src.app.battle.scheduler.action.ActSectionNext"
BattleCls.CActMaxRound              = require "src.app.battle.scheduler.action.ActMaxRound"
BattleCls.CActUltSkillReady         = require "src.app.battle.scheduler.action.ActUltSkillReady"
BattleCls.CActUltSkillEnd           = require "src.app.battle.scheduler.action.ActUltSkillEnd"
BattleCls.CActGuide                 = require "src.app.battle.scheduler.action.ActGuide"
BattleCls.CActOccupyCD              = require "src.app.battle.scheduler.action.ActOccupyCD"
BattleCls.CActStolen                = require "src.app.battle.scheduler.action.ActStolen"
BattleCls.CActLink                  = require "src.app.battle.scheduler.action.ActLink"
BattleCls.CActSPSeal                = require "src.app.battle.scheduler.action.ActSPSeal"
BattleCls.CActShiftLoc              = require "src.app.battle.scheduler.action.ActShiftLoc"
BattleCls.CActEightDiagrams         = require "src.app.battle.scheduler.action.ActEightDiagrams"

BattleCls.CActGroup                 = require "src.app.battle.scheduler.ActGroup"

BattleCls.CRoundBase                = require "src.app.battle.scheduler.round.RoundBase"
BattleCls.CRoundBattleStart         = require "src.app.battle.scheduler.round.RoundBattleStart"
BattleCls.CRoundBattleRunning       = require "src.app.battle.scheduler.round.RoundBattleRunning"
BattleCls.CRoundBattleNext          = require "src.app.battle.scheduler.round.RoundBattleNext"
BattleCls.CRoundBattleEnd           = require "src.app.battle.scheduler.round.RoundBattleEnd"
BattleCls.CRoundSectionStart        = require "src.app.battle.scheduler.round.RoundSectionStart"
BattleCls.CRoundSectionNext         = require "src.app.battle.scheduler.round.RoundSectionNext"
BattleCls.CRoundOccupyCD            = require "src.app.battle.scheduler.round.RoundOccupyCD"
BattleCls.CRoundMaxRound            = require "src.app.battle.scheduler.round.RoundMaxRound"

BattleCls.CPlayerBase               = require "src.app.battle.actionPlayer.PlayerBase"
BattleCls.CPlayerAbstractSkill      = require "src.app.battle.actionPlayer.PlayerAbstractSkill"
BattleCls.CPlayerAttackBase         = require "src.app.battle.actionPlayer.PlayerAttackBase"
BattleCls.CPlayerCloseAttack        = require "src.app.battle.actionPlayer.PlayerCloseAttack"
BattleCls.CPlayerRangeAttack        = require "src.app.battle.actionPlayer.PlayerRangeAttack"
BattleCls.CPlayerCommonSkill        = require "src.app.battle.actionPlayer.PlayerCommonSkill"
BattleCls.CPlayerChariotSeparatingSkill
                                    = require "src.app.battle.actionPlayer.PlayerChariotSeparatingSkill"
BattleCls.CPlayerSoloWinSkill       = require "src.app.battle.actionPlayer.PlayerSoloWinSkill"
BattleCls.CPlayerSP                 = require "src.app.battle.actionPlayer.PlayerSP"
BattleCls.CPlayerMultiHitSupported  = require "src.app.battle.actionPlayer.PlayerMultiHitSupported"
BattleCls.CPlayerHurt               = require "src.app.battle.actionPlayer.PlayerHurt"
BattleCls.CPlayerRecover            = require "src.app.battle.actionPlayer.PlayerRecover"
BattleCls.CPlayerModifyHPMax        = require "src.app.battle.actionPlayer.PlayerModifyHPMax" 
BattleCls.CPlayerHitBack            = require "src.app.battle.actionPlayer.PlayerHitBack"
BattleCls.CPlayerDodge              = require "src.app.battle.actionPlayer.PlayerDodge"
BattleCls.CPlayerEvade              = require "src.app.battle.actionPlayer.PlayerEvade"
BattleCls.CPlayerGemDamage          = require "src.app.battle.actionPlayer.PlayerGemDamage"
BattleCls.CPlayerMiss               = require "src.app.battle.actionPlayer.PlayerMiss"
BattleCls.CPlayerDie                = require "src.app.battle.actionPlayer.PlayerDie"
BattleCls.CPlayerAddBuff            = require "src.app.battle.actionPlayer.PlayerAddBuff"
BattleCls.CPlayerRemoveBuff         = require "src.app.battle.actionPlayer.PlayerRemoveBuff"
BattleCls.CPlayerModifyBuff         = require "src.app.battle.actionPlayer.PlayerModifyBuff"
BattleCls.CPlayerSolo               = require "src.app.battle.actionPlayer.PlayerSolo"   
BattleCls.CPlayerBattleStart        = require "src.app.battle.actionPlayer.PlayerBattleStart"
BattleCls.CPlayerBattleNext         = require "src.app.battle.actionPlayer.PlayerBattleNext"
BattleCls.CPlayerBattleEnd          = require "src.app.battle.actionPlayer.PlayerBattleEnd"
BattleCls.CPlayerSectionStart       = require "src.app.battle.actionPlayer.PlayerSectionStart"
BattleCls.CPlayerSectionNext        = require "src.app.battle.actionPlayer.PlayerSectionNext"
BattleCls.CPlayerBuffExecute        = require "src.app.battle.actionPlayer.PlayerBuffExecute"
BattleCls.CPlayerMaxRound           = require "src.app.battle.actionPlayer.PlayerMaxRound"
BattleCls.CPlayerUltSkillReady      = require "src.app.battle.actionPlayer.PlayerUltSkillReady"
BattleCls.CPlayerUltSkillEnd        = require "src.app.battle.actionPlayer.PlayerUltSkillEnd"
BattleCls.CPlayerGuide              = require "src.app.battle.actionPlayer.PlayerGuide"
BattleCls.CPlayerOccupyCD           = require "src.app.battle.actionPlayer.PlayerOccupyCD"
BattleCls.CPlayerStolen             = require "src.app.battle.actionPlayer.PlayerStolen"
BattleCls.CPlayerDamageTransferBridge = require "src.app.battle.actionPlayer.PlayerDamageTransferBridge"
BattleCls.CPlayerLinkDamageTransfer = require "src.app.battle.actionPlayer.PlayerLinkDamageTransfer"
BattleCls.CPlayerLinkSPTransfer     = require "src.app.battle.actionPlayer.PlayerLinkSPTransfer"
BattleCls.CPlayerSPSeal             = require "src.app.battle.actionPlayer.PlayerSPSeal"
BattleCls.CPlayerShiftLoc           = require "src.app.battle.actionPlayer.PlayerShiftLoc"

BattleCls.CPlayerNiePan             = require "src.app.battle.actionPlayer.specificSkill.PlayerNiePan"
BattleCls.CPlayerBaiHuHuShen        = require "src.app.battle.actionPlayer.specificSkill.PlayerBaiHuHuShen"
BattleCls.CPlayerYuXiHuShen         = require "src.app.battle.actionPlayer.specificSkill.PlayerYuXiHuShen"
BattleCls.CPlayerRenZheWuDi         = require "src.app.battle.actionPlayer.specificSkill.PlayerRenZheWuDi"
BattleCls.CPlayerFengHuangYuYi      = require "src.app.battle.actionPlayer.specificSkill.PlayerFengHuangYuYi"

BattleCls.PlayerBuffPhoenixPlumageAbsorbDamage
                                    = require "src.app.battle.actionPlayer.specificSkill.PlayerBuffPhoenixPlumageAbsorbDamage"
BattleCls.PlayerBuffPhoenixPlumageStrengthenSelf
                                    = require "src.app.battle.actionPlayer.specificSkill.PlayerBuffPhoenixPlumageStrengthenSelf"
BattleCls.CPlayerBuffEightDiagrams  = require "src.app.battle.actionPlayer.specificSkill.PlayerBuffEightDiagrams"
BattleCls.CPlayerBuffEightDiagramsEvolvation8
= require "src.app.battle.actionPlayer.specificSkill.PlayerBuffEightDiagramsEvolvation8"

BattleCls.CPlayerHouYiSheRi         = require "src.app.battle.actionPlayer.specificSkill.PlayerHouYiSheRi"
BattleCls.CPlayerYiQiDangQian       = require "src.app.battle.actionPlayer.specificSkill.PlayerYiQiDangQian"
BattleCls.CPlayerQiJinQiChu         = require "src.app.battle.actionPlayer.specificSkill.PlayerQiJinQiChu"
BattleCls.CPlayerBaiZhanBaiSheng    = require "src.app.battle.actionPlayer.specificSkill.PlayerBaiZhanBaiSheng"
BattleCls.CPlayerBaMenJinSuo        = require "src.app.battle.actionPlayer.specificSkill.PlayerBaMenJinSuo"
BattleCls.CPlayerTianShengLiZhi     = require "src.app.battle.actionPlayer.specificSkill.PlayerTianShengLiZhi"
BattleCls.CPlayerBaiYiDuJiang       = require "src.app.battle.actionPlayer.specificSkill.PlayerBaiYiDuJiang"
BattleCls.CPlayerYeHuoLiaoYuan      = require "src.app.battle.actionPlayer.specificSkill.PlayerYeHuoLiaoYuan"
BattleCls.CPlayerShuangLengChangHe  = require "src.app.battle.actionPlayer.specificSkill.PlayerShuangLengChangHe"
BattleCls.CPlayerHaiXiaoFengJuan    = require "src.app.battle.actionPlayer.specificSkill.PlayerHaiXiaoFengJuan"
BattleCls.CPlayerTianDiTongShou     = require "src.app.battle.actionPlayer.specificSkill.PlayerTianDiTongShou"
BattleCls.CPlayerQingLongBaiWei     = require "src.app.battle.actionPlayer.specificSkill.PlayerQingLongBaiWei"
BattleCls.CPlayerDiLieYiJi          = require "src.app.battle.actionPlayer.specificSkill.PlayerDiLieYiJi"
BattleCls.CPlayerLongHuangTianJiang = require "src.app.battle.actionPlayer.specificSkill.PlayerLongHuangTianJiang"
BattleCls.CPlayerLongHuangTianJiangStoryExecute
                                    = require "src.app.battle.actionPlayer.specificSkill.PlayerLongHuangTianJiangStoryExecute"
BattleCls.CPlayerWanFuMoDi          = require "src.app.battle.actionPlayer.specificSkill.PlayerWanFuMoDi"
BattleCls.CPlayerTianXiaWuShuang    = require "src.app.battle.actionPlayer.specificSkill.PlayerTianXiaWuShuang"
BattleCls.CPlayerYuanHunChanRao     = require "src.app.battle.actionPlayer.specificSkill.PlayerYuanHunChanRao"
BattleCls.CPlayerFengJuanCanYun     = require "src.app.battle.actionPlayer.specificSkill.PlayerFengJuanCanYun"
BattleCls.CPlayerHuangTianZhenNu    = require "src.app.battle.actionPlayer.specificSkill.PlayerHuangTianZhenNu"
BattleCls.CPlayerLuoChaDuanHun      = require "src.app.battle.actionPlayer.specificSkill.PlayerLuoChaDuanHun"
BattleCls.CPlayerAoXiaoSiFang       = require "src.app.battle.actionPlayer.specificSkill.PlayerAoXiaoSiFang"
BattleCls.CPlayerFeiHongHengJiang   = require "src.app.battle.actionPlayer.specificSkill.PlayerFeiHongHengJiang"
BattleCls.CPlayerBaiZhanXiongShi    = require "src.app.battle.actionPlayer.specificSkill.PlayerBaiZhanXiongShi"
BattleCls.CPlayerYunTaiShenJiang    = require "src.app.battle.actionPlayer.specificSkill.PlayerYunTaiShenJiang"
BattleCls.CPlayerZhiHuoXi           = require "src.app.battle.actionPlayer.specificSkill.PlayerZhiHuoXi"
BattleCls.CPlayerPoSuiXuKong        = require "src.app.battle.actionPlayer.specificSkill.PlayerPoSuiXuKong"
BattleCls.CPlayerYinYangLianJi      = require "src.app.battle.actionPlayer.specificSkill.PlayerYinYangLianJi"
BattleCls.CPlayerXuChuSkill         = require "src.app.battle.actionPlayer.specificSkill.PlayerXuChuSkill"
BattleCls.CPlayerQiaoShanZhenHuEvolvation1 = require "src.app.battle.actionPlayer.specificSkill.PlayerQiaoShanZhenHuEvolvation1"
BattleCls.CPlayerQiaoShanZhenHuEvolvation2 = require "src.app.battle.actionPlayer.specificSkill.PlayerQiaoShanZhenHuEvolvation2"
BattleCls.CPlayerFengChiDianChe     = require "src.app.battle.actionPlayer.specificSkill.PlayerFengChiDianChe"
BattleCls.CPlayerNiWoZheSi          = require "src.app.battle.actionPlayer.specificSkill.PlayerNiWoZheSi"
BattleCls.CPlayerZhiGeXingRen       = require "src.app.battle.actionPlayer.specificSkill.PlayerZhiGeXingRen"
BattleCls.CPlayerFengLeiJian        = require "src.app.battle.actionPlayer.specificSkill.PlayerFengLeiJian"
BattleCls.CPlayerTianJingDiDong     = require "src.app.battle.actionPlayer.specificSkill.PlayerTianJingDiDong"
BattleCls.CPlayerHuFengHuanYu       = require "src.app.battle.actionPlayer.specificSkill.PlayerHuFengHuanYu"
BattleCls.CPlayerFengHouBaZhen      = require "src.app.battle.actionPlayer.specificSkill.PlayerFengHouBaZhen"
BattleCls.CPlayerHuoLongJiangShi    = require "src.app.battle.actionPlayer.specificSkill.PlayerHuoLongJiangShi"
BattleCls.CPlayerBaWangHuHou2   	= require "src.app.battle.actionPlayer.specificSkill.PlayerBaWangHuHou2"
BattleCls.CPlayerHuaRongYueMao    	= require "src.app.battle.actionPlayer.specificSkill.PlayerHuaRongYueMao"

BattleCls.CPlayerResTroopSkill      = require "src.app.battle.actionPlayer.specificSkill.PlayerResTroopSkill"

BattleCls.CPlayerHuoLongChuShui     = require "src.app.battle.actionPlayer.specificSkill.PlayerHuoLongChuShui"
BattleCls.CPlayerLieHuoLiuXing      = require "src.app.battle.actionPlayer.specificSkill.PlayerLieHuoLiuXing"
BattleCls.CPlayerLieYanDiYu         = require "src.app.battle.actionPlayer.specificSkill.PlayerLieYanDiYu"
BattleCls.CPlayerLianNuKuangXiao    = require "src.app.battle.actionPlayer.specificSkill.PlayerLianNuKuangXiao"
BattleCls.CPlayerYanQiXiGu    		= require "src.app.battle.actionPlayer.specificSkill.PlayeYanQiXiGu"

BattleCls.CPlayerXingRiJianLao    	= require "src.app.battle.actionPlayer.specificSkill.PlayerXingRiJianLao"

BattleCls.CTroopMgr                 = require "src.app.battle.entity.TroopMgr"

BattleCls.CBattlefieldEntity        = require "src.app.battle.entity.BattlefieldEntity"
BattleCls.CEntityTroopBase          = require "src.app.battle.entity.EntityTroopBase"
BattleCls.CEntityTroop              = require "src.app.battle.entity.EntityTroop"
BattleCls.CEntityCloseTroop         = require "src.app.battle.entity.EntityCloseTroop"
BattleCls.CEntityRangeTroop         = require "src.app.battle.entity.EntityRangeTroop"
BattleCls.CEntityChariotTroop       = require "src.app.battle.entity.EntityChariotTroop"
BattleCls.CEntityEvolvableTroopExtend = require "src.app.battle.entity.EntityEvolvableTroopExtend"
BattleCls.CEntityXuChuTroop         = require "src.app.battle.entity.specific.EntityXuChuTroop"
BattleCls.CEntityZhuGeLiangTroop    = require "src.app.battle.entity.specific.EntityZhuGeLiangTroop"

BattleCls.CBattlefieldDisplay       = require "src.app.battle.display.battlefieldDisplay.basic.BattlefieldDisplay"
BattleCls.CBattlefieldDisplayEffectExtend
                                    = require "src.app.battle.display.battlefieldDisplay.basic.BattlefieldDisplayEffectExtend"
BattleCls.CDispVehicleAdapter       = require "src.app.battle.display.battlefieldDisplay.basic.DispVehicleAdapter"
BattleCls.CDispStreak               = require "src.app.battle.display.battlefieldDisplay.basic.DispStreak"

BattleCls.CDispTroopBase            = require "src.app.battle.display.battlefieldDisplay.troop.DispTroopBase"
BattleCls.CDispTroop                = require "src.app.battle.display.battlefieldDisplay.troop.DispTroop"
BattleCls.CDispCloseTroop           = require "src.app.battle.display.battlefieldDisplay.troop.DispCloseTroop"
BattleCls.CDispRangeTroop           = require "src.app.battle.display.battlefieldDisplay.troop.DispRangeTroop"
BattleCls.CDispChariotTroop         = require "src.app.battle.display.battlefieldDisplay.troop.DispChariotTroop"
BattleCls.CDispEvolvableTroopExtend = require "src.app.battle.display.battlefieldDisplay.troop.DispEvolvableTroopExtend"
BattleCls.CDispXuChuTroop           = require "src.app.battle.display.battlefieldDisplay.troop.specific.DispXuChuTroop"
BattleCls.CDispZhuGeLiangTroop      = require "src.app.battle.display.battlefieldDisplay.troop.specific.DispZhuGeLiangTroop"

BattleCls.CDispAvatar               = require "src.app.battle.display.battlefieldDisplay.avatar.DispAvatar"
BattleCls.CDispHero                 = require "src.app.battle.display.battlefieldDisplay.avatar.DispHero"
BattleCls.CDispChariot              = require "src.app.battle.display.battlefieldDisplay.avatar.DispChariot"
BattleCls.CDispEvolvableHeroExtend  = require "src.app.battle.display.battlefieldDisplay.avatar.DispEvolvableHeroExtend"
BattleCls.CDispXuChu                = require "src.app.battle.display.battlefieldDisplay.avatar.specific.DispXuChu"
BattleCls.CDispZhuGeLiang           = require "src.app.battle.display.battlefieldDisplay.avatar.specific.DispZhuGeLiang"
BattleCls.CDispZhangFei             = require "src.app.battle.display.battlefieldDisplay.avatar.specific.DispZhangFei"
BattleCls.CDispLvBu                 = require "src.app.battle.display.battlefieldDisplay.avatar.specific.DispLvBu"

BattleCls.CDispVortex               = require "src.app.battle.display.battlefieldDisplay.effect.DispVortex"
BattleCls.CDispAbsorptiveBall       = require "src.app.battle.display.battlefieldDisplay.effect.DispAbsorptiveBall"

BattleCls.CDispYunTaiShenJiangHorse = require "src.app.battle.display.battlefieldDisplay.effect.DispYunTaiShenJiangHorse"

BattleCls.CTroopUI                  = require "src.app.battle.display.battlefieldDisplay.ui.TroopUI"
BattleCls.CDialogBubbleUI           = require "src.app.battle.display.battlefieldDisplay.ui.DialogBubbleUI"
BattleCls.CGroundSidesMarkUI        = require "src.app.battle.display.battlefieldDisplay.ui.GroundSidesMarkUI"

BattleCls.CStageEffectDisplay       = require "src.app.battle.display.stageEffectDisplay.basic.StageEffectDisplay"

BattleCls.CEffParaCurve             = require "src.app.battle.display.stageEffectDisplay.basic.EffParaCurve"
BattleCls.CEffLine                  = require "src.app.battle.display.stageEffectDisplay.basic.EffLine"
BattleCls.CEffStreak                = require "src.app.battle.display.stageEffectDisplay.basic.EffStreak"
BattleCls.CEffGuided                = require "src.app.battle.display.stageEffectDisplay.basic.EffGuided"
BattleCls.CEffConnecter             = require "src.app.battle.display.stageEffectDisplay.basic.EffConnecter"

BattleCls.CEffArrow                 = require "src.app.battle.display.stageEffectDisplay.specific.EffArrow"
BattleCls.CEffRock                  = require "src.app.battle.display.stageEffectDisplay.specific.EffRock"
BattleCls.CEffFireball              = require "src.app.battle.display.stageEffectDisplay.specific.EffFireball"
BattleCls.CEffFlyWheel              = require "src.app.battle.display.stageEffectDisplay.specific.EffFlyWheel"
BattleCls.CEffHugeArrow             = require "src.app.battle.display.stageEffectDisplay.specific.EffHugeArrow"
BattleCls.CEffBlueArrow             = require "src.app.battle.display.stageEffectDisplay.specific.EffBlueArrow"
BattleCls.CEffLightStreak           = require "src.app.battle.display.stageEffectDisplay.specific.EffLightStreak"
BattleCls.CEffLaser                 = require "src.app.battle.display.stageEffectDisplay.specific.EffLaser"
BattleCls.CEffCurbChain             = require "src.app.battle.display.stageEffectDisplay.specific.EffCurbChain"

BattleCls.CTextNode                 = require "src.app.battle.display.textNode.TextNode"
BattleCls.CTextNodeLabel            = require "src.app.battle.display.textNode.TextNodeLabel"
BattleCls.CTextNodeHurt             = require "src.app.battle.display.textNode.TextNodeHurt"
BattleCls.CTextNodeHurtCritical     = require "src.app.battle.display.textNode.TextNodeHurtCritical"
BattleCls.CTextNodeHurtExtraDamage  = require "src.app.battle.display.textNode.TextNodeHurtExtraDamage"
BattleCls.CTextNodeAbsorb           = require "src.app.battle.display.textNode.TextNodeAbsorb"
BattleCls.CTextNodeReduceDamage     = require "src.app.battle.display.textNode.TextNodeReduceDamage"
BattleCls.CTextNodeRecover          = require "src.app.battle.display.textNode.TextNodeRecover"
BattleCls.CTextNodeBuffAttr         = require "src.app.battle.display.textNode.TextNodeBuffAttr"
BattleCls.CTextNodeBuffStatus       = require "src.app.battle.display.textNode.TextNodeBuffStatus"
BattleCls.CTextNodeSoloResult       = require "src.app.battle.display.textNode.TextNodeSoloResult"
BattleCls.CTextNodeSkillName        = require "src.app.battle.display.textNode.TextNodeSkillName"
BattleCls.CTextNodeSkillNameWithPic = require "src.app.battle.display.textNode.TextNodeSkillNameWithPic"
BattleCls.CTextNodeKillingSP        = require "src.app.battle.display.textNode.TextNodeKillingSP"
BattleCls.CTextNodeExecuted         = require "src.app.battle.display.textNode.TextNodeExecuted"
BattleCls.CTextNodeCombo            = require "src.app.battle.display.textNode.TextNodeCombo"

BattleCls.CBuff                     = require "src.app.battle.data.Buff"
BattleCls.CBuffCmd                  = require "src.app.battle.data.BuffCmd"

BattleCls.CBuffCmdAbstractPlayer    = require "src.app.battle.buffCmdPlayer.BuffCmdAbstractPlayer"
BattleCls.CBCAttrPlayer             = require "src.app.battle.buffCmdPlayer.BCAttrPlayer"
BattleCls.CBCStatusPlayer           = require "src.app.battle.buffCmdPlayer.BCStatusPlayer"
BattleCls.CBCHeroShieldersRotatingPlayer
                                    = require "src.app.battle.buffCmdPlayer.BCHeroShieldersRotatingPlayer"
BattleCls.CBCHeroShieldersMaskedPlayer
                                    = require "src.app.battle.buffCmdPlayer.BCHeroShieldersMaskedPlayer"
BattleCls.CBCShielderFirePlayer     = require "src.app.battle.buffCmdPlayer.BCShielderFirePlayer"
BattleCls.CBCShielderMetalPlayer    = require "src.app.battle.buffCmdPlayer.BCShielderMetalPlayer"
BattleCls.CBCShielderWhiteTigerPlayer
                                    = require "src.app.battle.buffCmdPlayer.BCShielderWhiteTigerPlayer"
BattleCls.CBCShielderMagicPlayer    = require "src.app.battle.buffCmdPlayer.BCShielderMagicPlayer"
BattleCls.CBCShielderKanPlayer      = require "src.app.battle.buffCmdPlayer.BCShielderKanPlayer"
BattleCls.CBCShielderFalchionPlayer = require "src.app.battle.buffCmdPlayer.BCShielderFalchionPlayer"
BattleCls.CBLanternPlayer
                                    = require "src.app.battle.buffCmdPlayer.BCLanternPlayer"
BattleCls.CBLanternBerserkPlayer
                                    = require "src.app.battle.buffCmdPlayer.BCLanternBerserkPlayer"
BattleCls.CBCDisappearedPlayer      = require "src.app.battle.buffCmdPlayer.BCDisappearedPlayer"
BattleCls.CBCSealPlayer             = require "src.app.battle.buffCmdPlayer.BCSealPlayer"
BattleCls.CBCEvolvationPlayer       = require "src.app.battle.buffCmdPlayer.BCEvolvationPlayer"
BattleCls.CBCSwordMaleFamalePlayer  = require "src.app.battle.buffCmdPlayer.BCSwordMaleFamalePlayer"
BattleCls.CBCTauntPlayer            = require "src.app.battle.buffCmdPlayer.BCTauntPlayer"
BattleCls.CBCBloodthirstyPlayer     = require "src.app.battle.buffCmdPlayer.BCBloodthirstyPlayer"
BattleCls.CBCMarkAoXiaoSiFangPlayer = require "src.app.battle.buffCmdPlayer.specificBuffCmd.BCMarkAoXiaoSiFangPlayer"
BattleCls.CBCLinkingPlayer          = require "src.app.battle.buffCmdPlayer.BCLinkingPlayer"
BattleCls.CBCLinkingBaiZhanXiongShiPlayer
                                    = require "src.app.battle.buffCmdPlayer.specificBuffCmd.BCLinkingBaiZhanXiongShiPlayer"
BattleCls.CBCLinkingTaiJiZhenYanPlayer
                                    = require "src.app.battle.buffCmdPlayer.specificBuffCmd.BCLinkingTaiJiZhenYanPlayer"

BattleCls.CBattleBuff               = require "src.app.battle.data.BattleBuff"

BattleCls.CAvatarStateBase          = require "src.app.battle.display.battlefieldDisplay.avatar.avatarState.AvatarStateBase"
BattleMgr.IStateIdle                = (require "src.app.battle.display.battlefieldDisplay.avatar.avatarState.StateIdle").new()
BattleMgr.IStateMove                = (require "src.app.battle.display.battlefieldDisplay.avatar.avatarState.StateMove").new()
BattleMgr.IStateCloseAttack         = (require "src.app.battle.display.battlefieldDisplay.avatar.avatarState.StateCloseAttack").new()
BattleMgr.IStateShoot               = (require "src.app.battle.display.battlefieldDisplay.avatar.avatarState.StateShoot").new()
BattleMgr.IStateSkill               = (require "src.app.battle.display.battlefieldDisplay.avatar.avatarState.StateSkill").new()
BattleMgr.IStateSkillPrepare        = (require "src.app.battle.display.battlefieldDisplay.avatar.avatarState.StateSkillPrepare").new()
BattleMgr.IStateDie                 = (require "src.app.battle.display.battlefieldDisplay.avatar.avatarState.StateDie").new()
BattleMgr.IStateRevive              = (require "src.app.battle.display.battlefieldDisplay.avatar.avatarState.StateRevive").new()
BattleMgr.IStateHitted              = (require "src.app.battle.display.battlefieldDisplay.avatar.avatarState.StateHitted").new()

BattleCls.CMacroQueueScheduler      = require "src.app.battle.macroQueue.MacroQueueScheduler"
BattleCls.CMacroQueueTroopMgr       = require "src.app.battle.macroQueue.MacroQueueTroopMgr"

-------------------------------------------------------------------------

BattleCls.CBMEntityTroop            = require "src.app.battleMacro.BMEntityTroop"
BattleCls.CBMDispTroop              = require "src.app.battleMacro.BMDispTroop"

BattleCls.CBMTroopMgr               = require "src.app.battleMacro.BMTroopMgr"

BattleCls.CBMScheduler              = require "src.app.battleMacro.BMScheduler"

BattleCls.CBMActBase                = require "src.app.battleMacro.action.BMActBase"
BattleCls.CBMActHP                  = require "src.app.battleMacro.action.BMActHP"
BattleCls.CBMActIn                  = require "src.app.battleMacro.action.BMActIn"
BattleCls.CBMActOut                 = require "src.app.battleMacro.action.BMActOut"
BattleCls.CBMActFight               = require "src.app.battleMacro.action.BMActFight"
BattleCls.CBMActDuel                = require "src.app.battleMacro.action.BMActDuel"

BattleCls.CBMPlayerBase             = require "src.app.battleMacro.player.BMPlayerBase"
BattleCls.CBMPlayerHP               = require "src.app.battleMacro.player.BMPlayerHP"
BattleCls.CBMPlayerIn               = require "src.app.battleMacro.player.BMPlayerIn"
BattleCls.CBMPlayerOut              = require "src.app.battleMacro.player.BMPlayerOut"
BattleCls.CBMPlayerFight            = require "src.app.battleMacro.player.BMPlayerFight"
BattleCls.CBMPlayerDuel             = require "src.app.battleMacro.player.BMPlayerDuel"

BattleCls.CBMTroopUI                = require "src.app.battleMacro.BMTroopUI"

BattleCls.CBMFightPerformer         = require "src.app.battleMacro.performer.BMFightPerformer"
BattleCls.CBMDuelPerformer          = require "src.app.battleMacro.performer.BMDuelPerformer"

BattleCls.CCityBattleActBattleEnd   = require "src.app.battleMacro.specificBattle.cityBattle.action.CityBattleActBattleEnd"
BattleCls.CCityBattleActOccupyCD    = require "src.app.battleMacro.specificBattle.cityBattle.action.CityBattleActOccupyCD"
BattleCls.CCityBattlePlayerBattleEnd
                                    = require "src.app.battleMacro.specificBattle.cityBattle.player.CityBattlePlayerBattleEnd"
BattleCls.CCityBattlePlayerOccupyCD = require "src.app.battleMacro.specificBattle.cityBattle.player.CityBattlePlayerOccupyCD"

BattleCls.CCityBattleTroopMgr       = require "src.app.battleMacro.specificBattle.cityBattle.CityBattleTroopMgr"
BattleCls.CCityBattleScheduler      = require "src.app.battleMacro.specificBattle.cityBattle.CityBattleScheduler"

BattleCls.CStoryBattleActCommand    = require "src.app.battleMacro.specificBattle.storyBattle.action.StoryBattleActCommand"

BattleCls.CStoryBattlePlayerCommand = require "src.app.battleMacro.specificBattle.storyBattle.player.StoryBattlePlayerCommand"

BattleCls.CStoryBattleTroopMgr      = require "src.app.battleMacro.specificBattle.storyBattle.StoryBattleTroopMgr"
BattleCls.CStoryBattleScheduler     = require "src.app.battleMacro.specificBattle.storyBattle.StoryBattleScheduler"