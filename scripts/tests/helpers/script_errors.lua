-----------------------------------
-- A script error does not fail a test by itself, the run only does less than it should.
-----------------------------------
local scriptErrors = {}

-- Fails when a script in one of these places had an error since the test began. For after_each.
function scriptErrors.assertNone(places)
    for _, line in ipairs(xi.test.world:getLogs()) do
        for _, place in ipairs(places) do
            local isError = string.find(line, 'erro', 1, true) and string.find(line, place, 1, true)
            assert(not isError, line)
        end
    end
end

-- For every test of an instance.
function scriptErrors.assertNoneInInstances()
    scriptErrors.assertNone({ './scripts/instances/', './scripts/globals/instance/' })
end

return scriptErrors
