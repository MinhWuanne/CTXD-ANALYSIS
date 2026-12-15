local EffLine = class("EffLine", BattleCls.CEffParaCurve)

function EffLine:Init(node, speed, rotate, modifyTargetPosByHalfNodeWidth, ease, easeParams)
    BattleCls.CEffParaCurve.Init(self, node, speed, rotate, modifyTargetPosByHalfNodeWidth, 0, ease, easeParams)
end

return EffLine