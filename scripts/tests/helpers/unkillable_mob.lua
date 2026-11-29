---@param cleanup? fun(mob: CTestEntity)
---@return fun(target: CTestEntity)
local function useUnkillableMob(cleanup)
    local mob
    local unkillable

    after_each(function()
        if mob then
            local target = mob
            mob = nil
            target:setUnkillable(unkillable)
            if cleanup then
                cleanup(target)
            end
        end
    end)

    return function(target)
        assert(not mob, 'this fixture already has an unkillable mob')
        mob        = target
        unkillable = target:getUnkillable()
        target:setUnkillable(true)
    end
end

return useUnkillableMob
