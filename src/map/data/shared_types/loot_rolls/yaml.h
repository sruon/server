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

#pragma once

#include "data/enums/drop_rate.h"
#include "data/yaml/enum_token.h"

#include <glaze/glaze.hpp>

#include <map>
#include <optional>
#include <string>
#include <variant>
#include <vector>

namespace xi::data::shared
{

// A drop rate can be DropRate enum
// chance: uncommon
//
// Or a floating percentage
// chance: 70.5
using Chance = std::variant<yaml::EnumToken<xi::DropRate>, double>;

// Array form for even-odds items.
// one_of: [fire_cluster, ice_cluster]
//
// Map form for weighted chances. Must sum to 100. 'nothing' is a valid name.
// one_of:
//   fire_cluster: 80.0
//   ice_cluster:  10.0
//   nothing:      10.0
using OneOf = std::variant<std::vector<std::string>, std::map<std::string, double>>;

struct LootRoll
{
    Chance                     chance{};
    std::optional<std::string> item;   // TODO: Use actual item enums
    std::optional<OneOf>       one_of; // TODO: Use actual item enums
};

} // namespace xi::data::shared

template <>
struct glz::json_schema<xi::data::shared::LootRoll>
{
    glz::schema chance{ .description = "How often this roll yields anything: one of the drop_rate names, or a percentage between 0 and 100 when it falls between them." };
    glz::schema item{ .description = "The item it yields. Use one_of instead when the roll picks between several." };
    glz::schema one_of{ .description = "What the roll picks between once it fires. A list shares it evenly, a mapping gives each a percentage, and those must total 100. 'nothing' is a valid outcome." };
};
