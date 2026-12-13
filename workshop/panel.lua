-- Standalone view model. The host owns the clock, the input and the display.
return function(config)
    local previous, session, lastTime = {}, nil, nil
    local page, held = 1, false

    return function(input, view)
        assert(type(input.session) == 'string' and input.session ~= '', 'session required')
        local now = input.now
        assert(type(now) == 'number' and now >= 0 and now < math.huge, 'invalid clock')
        local powered = input.powered == true
        local tracks = powered and assert(view and view.tracks, 'missing snapshot') or {}
        local ids = {}
        for id in pairs(tracks) do ids[#ids + 1] = id end
        table.sort(ids)

        -- A new surface needs a full repaint even when the text is identical.
        local reset = session ~= input.session or now < lastTime
        if reset then previous = {} end
        local pages = math.max(1, math.ceil(#ids / config.rows))
        local down = input.nextPage == true
        if reset or not powered then
            page = 1
        elseif down and not held then
            page = page % pages + 1
        end
        page = math.min(page, pages)
        session, lastTime, held = input.session, now, down

        local fields = {
            title = powered and config.title or '',
            page = powered and string.format('%d/%d', page, pages) or '',
        }
        for slot = 1, config.rows do
            local id = ids[(page - 1) * config.rows + slot]
            fields['line' .. slot] = id and (id .. '  ' .. tracks[id].distanceStatus) or ''
        end

        local changes = {}
        for key, value in pairs(fields) do
            if previous[key] ~= value then changes[key] = value end
            previous[key] = value
        end
        return fields, changes
    end
end
