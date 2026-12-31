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

#include "data/datasets/mob_spell_lists/dataset.h"

#include "data/datasets/mob_spell_lists/yaml.h"
#include "data/yaml/read.h"

#include <algorithm>

namespace xi::data::datasets::mob_spell_lists
{

auto Dataset::decode(const std::string_view text) -> Records
{
    const auto document = yaml::read<YamlDocument>(text);

    Records records;
    for (const auto& [name, source] : document.mob_spell_lists)
    {
        records.push_back({
            .Id     = yaml::resolveNamedMapEntry<xi::MobSpellList>(name),
            .Name   = name,
            .Spells = shared::toMobSpells(source.spells, name),
        });
    }

    std::ranges::sort(records, {}, &MobSpellListData::Id);
    return records;
}

} // namespace xi::data::datasets::mob_spell_lists
