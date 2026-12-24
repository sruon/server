/*
===========================================================================

  Copyright (c) 2026 LandSandBoat Dev Teams

  This program is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see http://www.gnu.org/licenses/

===========================================================================
*/

#include "data/shared_types/loot_rolls/dataset.h"

#include "data/shared_types/loot_rolls/yaml.h"

#include <fmt/format.h>

#include <cmath>
#include <stdexcept>

namespace xi::data::shared
{

namespace
{

// Shares are basis points, so a whole roll is 10000 and a percentage keeps two decimals.
auto convertOneOf(const std::optional<OneOf>& source, const std::string_view context)
    -> std::vector<std::pair<std::string, uint16>>
{
    std::vector<std::pair<std::string, uint16>> members;
    if (!source)
    {
        return members;
    }

    if (const auto* even = std::get_if<std::vector<std::string>>(&*source))
    {
        if (even->empty())
        {
            throw std::runtime_error(fmt::format("{} has a one_of that names nothing", context));
        }

        members.reserve(even->size());
        for (const auto& name : *even)
        {
            members.emplace_back(name, uint16{ 1 });
        }
        return members;
    }

    const auto& shares = std::get<std::map<std::string, double>>(*source);

    uint32 total = 0;
    members.reserve(shares.size());
    for (const auto& [name, percent] : shares)
    {
        if (percent <= 0.0 || percent > 100.0)
        {
            throw std::runtime_error(fmt::format("{} gives one_of member '{}' a share of {}%, outside 0-100", context, name, percent));
        }

        const auto basisPoints = static_cast<uint16>(std::lround(percent * 100.0));
        total += basisPoints;
        members.emplace_back(name, basisPoints);
    }

    if (total != 10000)
    {
        throw std::runtime_error(fmt::format("{} has one_of shares totalling {}%, not 100", context, total / 100.0));
    }

    return members;
}

// A name resolves straight to its per-mille rate. A percentage is the only form needing conversion.
auto perMille(const Chance& chance, const std::string_view context) -> uint16
{
    if (const auto* tier = std::get_if<yaml::EnumToken<xi::DropRate>>(&chance))
    {
        return static_cast<uint16>(yaml::resolveEnum(*tier));
    }

    const auto percent = std::get<double>(chance);
    if (percent < 0.0 || percent > 100.0)
    {
        throw std::runtime_error(fmt::format("{} has a loot chance of {}%, outside 0-100", context, percent));
    }

    return static_cast<uint16>(std::lround(percent * 10.0));
}

} // namespace

auto toLootRolls(const std::vector<LootRoll>& source, const std::string_view context) -> std::vector<LootRollData>
{
    std::vector<LootRollData> rolls;
    rolls.reserve(source.size());
    for (const auto& roll : source)
    {
        if (roll.item.has_value() == roll.one_of.has_value())
        {
            throw std::runtime_error(fmt::format("{} has a loot roll that must name either an item or a one_of", context));
        }

        rolls.emplace_back(LootRollData{
            .Chance = perMille(roll.chance, context),
            .Item   = roll.item.value_or(std::string{}),
            .OneOf  = convertOneOf(roll.one_of, context),
        });
    }

    return rolls;
}

} // namespace xi::data::shared
