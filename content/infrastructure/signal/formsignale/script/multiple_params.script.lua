local function trim(s)
    return (tostring(s):match("^%s*(.-)%s*$"))
end

local function splitPipeList(str)
    local result = {}
    if str == nil then
        return result
    end
    local text = trim(str)
    if text == "" then
        return result
    end
    for part in string.gmatch(text, "[^|]+") do
        local item = trim(part)
        if item ~= "" then
            table.insert(result, item)
        end
    end
    return result
end

-- Zerlegt z. B. "=1", "==1", "<3", ">=2" oder "2" in (op, number)
local function parseCondition(rawSpec, defaultOp)
    if rawSpec == nil then
        return nil, nil
    end
    local s = trim(rawSpec)
    if s == "" then
        return nil, nil
    end

    local op, rest = s:match("^(==|~=|<|<=|>|>=|=)%s*(.+)$")
    if not op then
        op = defaultOp or ">="
        rest = s
    end

    if op == "=" then
        op = "=="
    end

    local num = tonumber(rest)
    if num == nil then
        return nil, nil
    end

    return op, num
end

local function compareValues(val, op, target)
    if op == "==" then
        return val == target
    elseif op == "~=" then
        return val ~= target
    elseif op == "<" then
        return val < target
    elseif op == "<=" then
        return val <= target
    elseif op == ">" then
        return val > target
    elseif op == ">=" then
        return val >= target
    end
    return false
end

function data()
    return {
        checkEnabledFn = function(capturedParams, params, scriptRefParams)
            if type(capturedParams) ~= "table" or type(params) ~= "table" then
                return "Disabled"
            end

            local keys = splitPipeList(capturedParams.key)
            local specs = splitPipeList(capturedParams.threshold)

            if #keys == 0 or #specs == 0 or #keys ~= #specs then
                return "Disabled"
            end

            for i, k in ipairs(keys) do
                local op, target = parseCondition(specs[i], ">=")
                local val = tonumber(params[k])

                if op == nil or target == nil or val == nil then
                    return "Enabled"
                end

                if not compareValues(val, op, target) then
                    return "Enabled"
                end
            end

            return "Disabled"
        end,
    }
end
