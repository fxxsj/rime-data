--- 单目计算器
function wubi091_calculator(input, seg)
    if string.find(input, 'jsq') ~= nil then -- 匹配 jsq 开头的字符串
        local _, _, a, operation, b = string.find(input, "jsq(%d+%.?%d*)([%+%-%*/])(%d+%.?%d*)")
        local result = 0
        if operation == '+' then
            result = a + b
        elseif operation == '-' then
            result = a - b
        elseif operation == '*' then
            result = a * b
        elseif operation == '/' then
            result = a / b
        end
        yield(Candidate("jsq", seg.start, seg._end, result, "计算器"))
    end
end

return wubi091_calculator
