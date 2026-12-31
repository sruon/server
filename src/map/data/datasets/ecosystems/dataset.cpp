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

#include "data/datasets/ecosystems/dataset.h"

#include "data/datasets/ecosystems/yaml.h"
#include "data/yaml/enum_keyed_map.h"
#include "data/yaml/read.h"

#include <fmt/format.h>

#include <map>
#include <optional>
#include <stdexcept>
#include <string>
#include <utility>

namespace xi::data::datasets::ecosystems
{

namespace
{

auto convertSpecies(const std::optional<std::map<std::string, wire::Species>>& entries)
    -> HashMap<xi::Species, SpeciesData>
{
    if (!entries)
    {
        return {};
    }

    HashMap<xi::Species, SpeciesData> species;
    for (const auto& [name, source] : *entries)
    {
        yaml::verifyNamedMapEntry<xi::Species>(name, source.id);
        if (source.id == 0)
        {
            throw std::runtime_error(fmt::format("species '{}' declares reserved id 0", name));
        }

        const auto id = static_cast<xi::Species>(source.id);
        if (!species.try_emplace(id, SpeciesData{ id, convertAttributes(source.attributes, name) }).second)
        {
            throw std::runtime_error(fmt::format("duplicate species id {}", source.id));
        }
    }
    return species;
}

auto convertFamilies(const std::optional<std::map<std::string, wire::Family>>& entries)
    -> HashMap<xi::Family, FamilyData>
{
    if (!entries)
    {
        return {};
    }

    HashMap<xi::Family, FamilyData> families;
    for (const auto& [name, source] : *entries)
    {
        const auto id = yaml::resolveNamedMapEntry<xi::Family>(name);
        families.try_emplace(id, FamilyData{ id, convertAttributes(source.attributes, name), convertSpecies(source.species) });
    }
    return families;
}

} // namespace

auto Dataset::decode(const std::string_view text) -> Records
{
    const auto document = yaml::read<YamlDocument>(text);
    Records    records;

    for (const auto& [name, source] : document.ecosystems)
    {
        const auto id = yaml::resolveNamedMapEntry<xi::Ecosystem>(name);
        records.try_emplace(id, EcosystemData{ id, convertAttributes(source.attributes, name), convertFamilies(source.families) });
    }
    return records;
}

} // namespace xi::data::datasets::ecosystems
