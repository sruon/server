---@meta

-- luacheck: ignore 241
---@class CInstance
local CInstance = {}

---@nodiscard
---@return string
function CInstance:getName()
end

---@nodiscard
---@return CZone
function CInstance:getZone()
end

---@nodiscard
---@return table
function CInstance:getChars()
end

---@nodiscard
---@return table
function CInstance:getMobs()
end

---@nodiscard
---@return table
function CInstance:getNpcs()
end

---@nodiscard
---@return integer seconds
function CInstance:getTimeLimit()
end

-- The assault block of instances.yaml. Appraisal and bonus are loot groups for utils.selectFromLootGroups.
---@nodiscard
---@return table
function CInstance:getAssault()
end

---@nodiscard
---@return table
function CInstance:getEntryPos()
end

---@nodiscard
---@return integer
function CInstance:getLevelCap()
end

---@nodiscard
---@return integer
function CInstance:getProgress()
end

---@nodiscard
---@param targid integer
---@param filterObj integer?
---@return CBaseEntity?
function CInstance:getEntity(targid, filterObj)
end

---@nodiscard
---@return integer
function CInstance:getStage()
end

---@nodiscard
---@param name string
---@return integer
function CInstance:getLocalVar(name)
end

---@param cap integer
---@return nil
function CInstance:setLevelCap(cap)
end

---@param seconds integer
---@return nil
function CInstance:setTimeLimit(seconds)
end

---@param seconds integer
---@return nil
function CInstance:setTimeLeft(seconds)
end

---@nodiscard
---@return integer seconds
function CInstance:getTimeLeft()
end

-- What was picked at the entrance, as given to createInstance.
---@nodiscard
---@return table<string, integer>
function CInstance:getSettings()
end

-- A warp from instances.yaml. Goes into setPos as it is.
---@nodiscard
---@param name string
---@return table
function CInstance:getWarp(name)
end

-- A list of places from instances.yaml. Each goes into setPos as it is.
---@nodiscard
---@param name string
---@return table[]
function CInstance:getPlaces(name)
end

---@param at table
---@return nil
function CInstance:setEntryPos(at)
end

---@param name string
---@param count integer? that many of them at random, or all
---@return integer[] ids of those that came up
function CInstance:spawnGroup(name, count)
end

-- Takes down every group that is up.
---@return nil
function CInstance:despawnGroups()
end

-- A table of the run's own, for anything a local variable can not hold.
---@nodiscard
---@return table
function CInstance:getData()
end

---@param progress integer
---@return nil
function CInstance:setProgress(progress)
end

---@param stage integer
---@return nil
function CInstance:setStage(stage)
end

---@param name string
---@param value integer
---@return nil
function CInstance:setLocalVar(name, value)
end

---@return nil
function CInstance:fail()
end

---@return boolean
function CInstance:failed()
end

---@return nil
function CInstance:complete()
end

---@return boolean
function CInstance:completed()
end

-- Plays the event of the exit and sends everyone there. Only needed when the exit has manual_release.
---@return nil
function CInstance:release()
end

---@param name string
---@return CBaseEntity?
function CInstance:insertAlly(name)
end

---@param entityTable table
---@return CBaseEntity?
function CInstance:insertDynamicEntity(entityTable)
end
