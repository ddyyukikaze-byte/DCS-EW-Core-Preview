-- Structural counterexample only. These tokens have no game or sensor meaning.
-- The input side cannot see the prior state or prescribe a result.
local function consume(history, sample)
    local distinct, total = {}, 0
    for _, token in ipairs(history) do
        distinct[token] = true
        total = total + 1
    end
    local count = 0
    for _ in pairs(distinct) do count = count + 1 end
    if not distinct[sample] then count = count + 1 end
    return {total = total + 1, distinct = count}
end

local function compare(history, original, alternative)
    return {
        baseline = consume(history, original),
        variant = consume(history, alternative),
    }
end

-- The exact same input substitution changes one result only in the first run.
local first = compare({'A'}, 'A', 'B')
local second = compare({'A', 'B'}, 'A', 'B')
for i, pair in ipairs({first, second}) do
    local a, b = pair.baseline, pair.variant
    print(string.format('PAIR=%d total=%d/%d distinct=%d/%d',
        i, a.total, b.total, a.distinct, b.distinct))
end
return {compare = compare, first = first, second = second}
