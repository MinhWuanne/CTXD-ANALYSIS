function cc.vec3GetAdd(v1, v2)
    return cc.vec3(v1.x + v2.x, v1.y + v2.y, v1.z + v2.z)
end

function cc.vec3Add(v1, v2)
    v1.x = v1.x + v2.x
    v1.y = v1.y + v2.y
    v1.z = v1.z + v2.z
    return v1
end

function cc.vec3GetSub(v1, v2)
    return cc.vec3(v1.x - v2.x, v1.y - v2.y, v1.z - v2.z)
end

function cc.vec3Sub(v1, v2)
    v1.x = v1.x - v2.x
    v1.y = v1.y - v2.y
    v1.z = v1.z - v2.z 
    return v1  
end

function cc.vec3GetCross(v1, v2)
    return cc.vec3(
        v1.y * v2.z - v1.z * v2.y,
        v1.z * v2.x - v1.x * v2.z,
        v1.x * v2.y - v1.y * v2.x)
end

function cc.vec3Cross(v1, v2)
    v1.x = v1.y * v2.z - v1.z * v2.y
    v1.y = v1.z * v2.x - v1.x * v2.z
    v1.z = v1.x * v2.y - v1.y * v2.x
    return v1
end

function cc.vec3GetDot(v1, v2)
    return v1.x * v2.x + v1.y * v2.y + v1.z * v2.z
end

function cc.vec3GetLength(v)
    return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
end

function cc.vec3GetLengthSquared(v)
    return v.x * v.x + v.y * v.y + v.z * v.z
end

function cc.vec3GetScale(v, scale)
    return cc.vec3(v.x * scale, v.y * scale, v.z * scale)
end

function cc.vec3Scale(v, scale)
    v.x = v.x * scale
    v.y = v.y * scale
    v.z = v.z * scale
    return v
end

function cc.vec3Normalize(v)
    local n = v.x * v.x + v.y * v.y + v.z * v.z
    if n == 1.0 then
        return v
    end

    n = math.sqrt(n)

    if n < 2e-37 then
        n = 0
    else
        n = 1.0 / n
    end

    v.x = v.x * n
    v.y = v.y * n
    v.z = v.z * n
    
    return v
end

function cc.vec3GetNormalize(v)
    return cc.vec3Normalize(cc.vec3(v.x, v.y, v.z))
end

function cc.vec3ClampMagnitude(v, maxMagnitude)
    local n = v.x * v.x + v.y * v.y + v.z * v.z
    if n > maxMagnitude * maxMagnitude then
        cc.vec3Scale(cc.vec3Normalize(v), maxMagnitude)
    end

    return v
end