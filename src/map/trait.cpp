/*
===========================================================================

  Copyright (c) 2010-2015 Darkstar Dev Teams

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

#include "trait.h"

#include "blue_trait.h"
#include "data/datasets/traits/dataset.h"
#include "lua/luautils.h"
#include "utils/dataset_loader.h"

/************************************************************************
 *                                                                       *
 *                                                                       *
 *                                                                       *
 ************************************************************************/
CTrait::CTrait(const xi::Trait id)
: m_id(id)
{
}

/************************************************************************
 *                                                                       *
 *  Namespace for trait loading                                          *
 *                                                                       *
 ************************************************************************/
namespace traits
{

namespace
{

xi::data::EnumArray<xi::Job, TraitList_t> PTraitsList; // Trait lists by job

} // namespace

/************************************************************************
 *                                                                       *
 *  LoadTraitList                                                        *
 *                                                                       *
 ************************************************************************/
void LoadTraitsList()
{
    const auto records = xi::data::loadDataset<xi::data::datasets::traits::Dataset>();

    for (const auto& entry : records.Jobs)
    {
        if (!luautils::IsContentEnabled(entry.Content))
        {
            continue;
        }

        auto* PTrait = new CTrait(entry.Id);

        PTrait->setJob(entry.Job);
        PTrait->setLevel(entry.Level);
        PTrait->setRank(entry.Rank);
        PTrait->setMod(entry.Mod);
        PTrait->setValue(entry.Value);
        PTrait->setMerit(entry.Merit);

        PTraitsList[entry.Job].emplace_back(PTrait);
    }

    for (const auto& entry : records.Blue)
    {
        auto* PTrait = new CBlueTrait(entry.Category, entry.Id, entry.Points, entry.GiftOnly);

        PTrait->setJob(xi::Job::BLU);
        PTrait->setRank(entry.Rank);
        PTrait->setMod(entry.Mod);
        PTrait->setValue(entry.Value);

        PTraitsList[xi::Job::BLU].emplace_back(PTrait);
    }
}

auto HasBlueTrait(const xi::Trait category) -> bool
{
    return std::ranges::any_of(PTraitsList[xi::Job::BLU],
                               [&](const CTrait* PTrait)
                               {
                                   const auto* PBlueTrait = dynamic_cast<const CBlueTrait*>(PTrait);
                                   return PBlueTrait && PBlueTrait->getCategory() == category;
                               });
}

void ClearTraitsList()
{
    // Manually cleanup traits list
    for (auto jobTraitList : PTraitsList)
    {
        for (auto trait : jobTraitList)
        {
            destroy(trait);
        }
        jobTraitList.clear();
    }
}

/************************************************************************
 *                                                                       *
 *  Get List of Traits by Main Job or Sub Job                            *
 *                                                                       *
 ************************************************************************/

auto GetTraits(xi::Job JobID) -> TraitList_t*
{
    if (std::to_underlying(JobID) >= MAX_JOBTYPE)
    {
        ShowWarningFmt("JobID ({}) exceeds MAX_JOBTYPE.", JobID);
        return nullptr;
    }

    return &PTraitsList[JobID];
}

}; // namespace traits
