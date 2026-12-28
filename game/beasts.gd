extends RefCounted
# SRD 5.2.1 • see LICENSE.md
const FORMS = {
 "Ape": {
  "unlock": 4,
  "speed": "30 ft., Climb 30 ft.",
  "ac": 12,
  "scores": [
   16,
   14,
   14,
   6,
   12,
   7
  ],
  "saves": [
   3,
   2,
   2,
   -2,
   1,
   -2
  ],
  "skills": {
   "Initiative": 2,
   "Athletics": 5,
   "Perception": 3
  },
  "text": "Medium Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 19 (3d8 + 6)\nSpeed 30 ft., Climb 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 16 | +3 | +3 |\n| Dex | 14 | +2 | +2 |\n| Con | 14 | +2 | +2 |\n| Int | 6 | -2 | -2 |\n| Wis | 12 | +1 | +1 |\n| Cha | 7 | -2 | -2 |\n\nSkills Athletics +5, Perception +3\nSenses Passive Perception 13\nLanguages None\nCR ½ (XP 100; PB +2)\n\n### Actions\n\nMultiattack. The ape makes two Fist attacks.\n\nFist. Melee Attack Roll: +5, reach 5 ft. Hit: 5 (1d4 + 3) Bludgeoning damage.\n\nRock (Recharge 6). Ranged Attack Roll: +5, range 25/50 ft. Hit: 10 (2d6 + 3) Bludgeoning damage."
 },
 "Baboon": {
  "unlock": 2,
  "speed": "30 ft., Climb 30 ft.",
  "ac": 12,
  "scores": [
   8,
   14,
   11,
   4,
   12,
   6
  ],
  "saves": [
   -1,
   2,
   0,
   -3,
   1,
   -2
  ],
  "skills": {
   "Initiative": 2
  },
  "text": "Small Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 3 (1d6)\nSpeed 30 ft., Climb 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 8 | -1 | -1 |\n| Dex | 14 | +2 | +2 |\n| Con | 11 | +0 | +0 |\n| Int | 4 | -3 | -3 |\n| Wis | 12 | +1 | +1 |\n| Cha | 6 | -2 | -2 |\n\nSenses Passive Perception 11\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nPack Tactics. The baboon has Advantage on an attack roll against a creature if at least one of the baboon’s allies is within 5 feet of the creature and the ally doesn’t have the Incapacitated condition.\n\n### Actions\n\nBite. Melee Attack Roll: +1, reach 5 ft. Hit: 1 (1d4 - 1) Piercing damage."
 },
 "Badger": {
  "unlock": 2,
  "speed": "20 ft., Burrow 5 ft.",
  "ac": 11,
  "scores": [
   10,
   11,
   16,
   2,
   12,
   5
  ],
  "saves": [
   0,
   0,
   3,
   -4,
   1,
   -3
  ],
  "skills": {
   "Initiative": 0,
   "Perception": 3
  },
  "text": "Tiny Beast, Unaligned\n\nAC 11 · Initiative +0 (10)\nHP 5 (1d4 + 3)\nSpeed 20 ft., Burrow 5 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 10 | +0 | +0 |\n| Dex | 11 | +0 | +0 |\n| Con | 16 | +3 | +3 |\n| Int | 2 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 5 | -3 | -3 |\n\nSkills Perception +3\nResistances Poison\nSenses Darkvision 30 ft.; Passive Perception 13\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Actions\n\nBite. Melee Attack Roll: +2, reach 5 ft. Hit: 1 Piercing damage."
 },
 "Bat": {
  "unlock": 8,
  "speed": "5 ft., Fly 30 ft.",
  "ac": 12,
  "scores": [
   2,
   15,
   8,
   2,
   12,
   4
  ],
  "saves": [
   -4,
   2,
   -1,
   -4,
   1,
   -3
  ],
  "skills": {
   "Initiative": 2
  },
  "text": "Tiny Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 1 (1d4 - 1)\nSpeed 5 ft., Fly 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 2 | -4 | -4 |\n| Dex | 15 | +2 | +2 |\n| Con | 8 | -1 | -1 |\n| Int | 2 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 4 | -3 | -3 |\n\nSenses Blindsight 60 ft.; Passive Perception 11\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Actions\n\nBite. Melee Attack Roll: +4, reach 5 ft. Hit: 1 Piercing damage."
 },
 "Black Bear": {
  "unlock": 4,
  "speed": "30 ft., Climb 30 ft., Swim 30 ft.",
  "ac": 11,
  "scores": [
   15,
   12,
   14,
   2,
   12,
   7
  ],
  "saves": [
   2,
   1,
   2,
   -4,
   1,
   -2
  ],
  "skills": {
   "Initiative": 1,
   "Perception": 5
  },
  "text": "Medium Beast, Unaligned\n\nAC 11 · Initiative +1 (11)\nHP 19 (3d8 + 6)\nSpeed 30 ft., Climb 30 ft., Swim 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 15 | +2 | +2 |\n| Dex | 12 | +1 | +1 |\n| Con | 14 | +2 | +2 |\n| Int | 2 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 7 | -2 | -2 |\n\nSkills Perception +5\nSenses Darkvision 60 ft.; Passive Perception 15\nLanguages None\nCR ½ (XP 100; PB +2)\n\n### Actions\n\nMultiattack. The bear makes two Rend attacks.\n\nRend. Melee Attack Roll: +4, reach 5 ft. Hit: 5 (1d6 + 2) Slashing damage."
 },
 "Blood Hawk": {
  "unlock": 8,
  "speed": "10 ft., Fly 60 ft.",
  "ac": 12,
  "scores": [
   6,
   14,
   10,
   3,
   14,
   5
  ],
  "saves": [
   -2,
   2,
   0,
   -4,
   2,
   -3
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 6
  },
  "text": "Small Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 7 (2d6)\nSpeed 10 ft., Fly 60 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 6 | -2 | -2 |\n| Dex | 14 | +2 | +2 |\n| Con | 10 | +0 | +0 |\n| Int | 3 | -4 | -4 |\n| Wis | 14 | +2 | +2 |\n| Cha | 5 | -3 | -3 |\n\nSkills Perception +6\nSenses Passive Perception 16\nLanguages None\nCR ⅛ (XP 25; PB +2)\n\n### Traits\n\nPack Tactics. The hawk has Advantage on an attack roll against a creature if at least one of the hawk’s allies is within 5 feet of the creature and the ally doesn’t have the Incapacitated condition.\n\n### Actions\n\nBeak. Melee Attack Roll: +4, reach 5 ft. Hit: 4 (1d4 + 2) Piercing damage, or 6 (1d8 + 2) Piercing damage if the target is Bloodied."
 },
 "Boar": {
  "unlock": 2,
  "speed": "40 ft.",
  "ac": 11,
  "scores": [
   13,
   11,
   14,
   2,
   9,
   5
  ],
  "saves": [
   1,
   0,
   2,
   -4,
   -1,
   -3
  ],
  "skills": {
   "Initiative": 0
  },
  "text": "Medium Beast, Unaligned\n\nAC 11 · Initiative +0 (10)\nHP 13 (2d8 + 4)\nSpeed 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 13 | +1 | +1 |\n| Dex | 11 | +0 | +0 |\n| Con | 14 | +2 | +2 |\n| Int | 2 | -4 | -4 |\n| Wis | 9 | -1 | -1 |\n| Cha | 5 | -3 | -3 |\n\nSenses Passive Perception 9\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Traits\n\nBloodied Fury. While Bloodied, the boar has Advantage on attack rolls.\n\n### Actions\n\nGore. Melee Attack Roll: +3, reach 5 ft. Hit: 4 (1d6 + 1) Piercing damage. If the target is a Medium or smaller creature and the boar moved 20+ feet straight toward it immediately before the hit, the target takes an extra 3 (1d6) Piercing damage and has the Prone condition."
 },
 "Brown Bear": {
  "unlock": 8,
  "speed": "40 ft., Climb 30 ft.",
  "ac": 11,
  "scores": [
   17,
   12,
   15,
   2,
   13,
   7
  ],
  "saves": [
   3,
   1,
   2,
   -4,
   1,
   -2
  ],
  "skills": {
   "Initiative": 1,
   "Perception": 3
  },
  "text": "Large Beast, Unaligned\n\nAC 11 · Initiative +1 (11)\nHP 22 (3d10 + 6)\nSpeed 40 ft., Climb 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 17 | +3 | +3 |\n| Dex | 12 | +1 | +1 |\n| Con | 15 | +2 | +2 |\n| Int | 2 | -4 | -4 |\n| Wis | 13 | +1 | +1 |\n| Cha | 7 | -2 | -2 |\n\nSkills Perception +3\nSenses Darkvision 60 ft.; Passive Perception 13\nLanguages None\nCR 1 (XP 200; PB +2)\n\n### Actions\n\nMultiattack. The bear makes one Bite attack and one Claw attack.\n\nBite. Melee Attack Roll: +5, reach 5 ft. Hit: 7 (1d8 + 3) Piercing damage.\n\nClaw. Melee Attack Roll: +5, reach 5 ft. Hit: 5 (1d4 + 3) Slashing damage. If the target is a Large or smaller creature, it has the Prone condition."
 },
 "Camel": {
  "unlock": 2,
  "speed": "50 ft.",
  "ac": 10,
  "scores": [
   15,
   8,
   17,
   2,
   11,
   5
  ],
  "saves": [
   2,
   -1,
   5,
   -4,
   0,
   -3
  ],
  "skills": {
   "Initiative": -1
  },
  "text": "Large Beast, Unaligned\n\nAC 10 · Initiative -1 (9)\nHP 17 (2d10 + 6)\nSpeed 50 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 15 | +2 | +2 |\n| Dex | 8 | -1 | -1 |\n| Con | 17 | +3 | +5 |\n| Int | 2 | -4 | -4 |\n| Wis | 11 | +0 | +0 |\n| Cha | 5 | -3 | -3 |\n\nSenses Darkvision 60 ft.; Passive Perception 10\nLanguages None\nCR ⅛ (XP 25; PB +2)\n\n### Actions\n\nBite. Melee Attack Roll: +4, reach 5 ft. Hit: 4 (1d4 + 2) Bludgeoning damage."
 },
 "Cat": {
  "unlock": 2,
  "speed": "40 ft., Climb 40 ft.",
  "ac": 12,
  "scores": [
   3,
   15,
   10,
   3,
   12,
   7
  ],
  "saves": [
   -4,
   4,
   0,
   -4,
   1,
   -2
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 3,
   "Stealth": 4
  },
  "text": "Tiny Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 2 (1d4)\nSpeed 40 ft., Climb 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 3 | -4 | -4 |\n| Dex | 15 | +2 | +4 |\n| Con | 10 | +0 | +0 |\n| Int | 3 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 7 | -2 | -2 |\n\nSkills Perception +3, Stealth +4\nSenses Darkvision 60 ft.; Passive Perception 13\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nJumper. The cat’s jump distance is determined using its Dexterity rather than its Strength.\n\n### Actions\n\nScratch. Melee Attack Roll: +4, reach 5 ft. Hit: 1 Slashing damage."
 },
 "Constrictor Snake": {
  "unlock": 2,
  "speed": "30 ft., Swim 30 ft.",
  "ac": 13,
  "scores": [
   15,
   14,
   12,
   1,
   10,
   3
  ],
  "saves": [
   2,
   2,
   1,
   -5,
   0,
   -4
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 2,
   "Stealth": 4
  },
  "text": "Large Beast, Unaligned\n\nAC 13 · Initiative +2 (12)\nHP 13 (2d10 + 2)\nSpeed 30 ft., Swim 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 15 | +2 | +2 |\n| Dex | 14 | +2 | +2 |\n| Con | 12 | +1 | +1 |\n| Int | 1 | -5 | -5 |\n| Wis | 10 | +0 | +0 |\n| Cha | 3 | -4 | -4 |\n\nSkills Perception +2, Stealth +4\nSenses Blindsight 10 ft.; Passive Perception 12\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Actions\n\nBite. Melee Attack Roll: +4, reach 5 ft. Hit: 6 (1d8 + 2) Piercing damage.\n\nConstrict. Strength Saving Throw: DC 12, one Medium or smaller creature the snake can see within 5 feet. Failure: 7 (3d4) Bludgeoning damage, and the target has the Grappled condition (escape DC 12)."
 },
 "Crab": {
  "unlock": 2,
  "speed": "20 ft., Swim 20 ft.",
  "ac": 11,
  "scores": [
   6,
   11,
   12,
   1,
   8,
   2
  ],
  "saves": [
   -2,
   0,
   1,
   -5,
   -1,
   -4
  ],
  "skills": {
   "Initiative": 0,
   "Stealth": 2
  },
  "text": "Tiny Beast, Unaligned\n\nAC 11 · Initiative +0 (10)\nHP 3 (1d4 + 1)\nSpeed 20 ft., Swim 20 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 6 | -2 | -2 |\n| Dex | 11 | +0 | +0 |\n| Con | 12 | +1 | +1 |\n| Int | 1 | -5 | -5 |\n| Wis | 8 | -1 | -1 |\n| Cha | 2 | -4 | -4 |\n\nSkills Stealth +2\nSenses Blindsight 30 ft.; Passive Perception 9\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nAmphibious. The crab can breathe air and water.\n\n### Actions\n\nClaw. Melee Attack Roll: +2, reach 5 ft. Hit: 1 Bludgeoning damage."
 },
 "Crocodile": {
  "unlock": 4,
  "speed": "20 ft., Swim 30 ft.",
  "ac": 12,
  "scores": [
   15,
   10,
   13,
   2,
   10,
   5
  ],
  "saves": [
   2,
   0,
   3,
   -4,
   0,
   -3
  ],
  "skills": {
   "Initiative": 0,
   "Stealth": 2
  },
  "text": "Large Beast, Unaligned\n\nAC 12 · Initiative +0 (10)\nHP 13 (2d10 + 2)\nSpeed 20 ft., Swim 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 15 | +2 | +2 |\n| Dex | 10 | +0 | +0 |\n| Con | 13 | +1 | +3 |\n| Int | 2 | -4 | -4 |\n| Wis | 10 | +0 | +0 |\n| Cha | 5 | -3 | -3 |\n\nSkills Stealth +2\nSenses Passive Perception 10\nLanguages None\nCR ½ (XP 100; PB +2)\n\n### Traits\n\nHold Breath. The crocodile can hold its breath for 1 hour.\n\n### Actions\n\nBite. Melee Attack Roll: +4, reach 5 ft. Hit: 6 (1d8 + 2) Piercing damage. If the target is a Medium or smaller creature, it has the Grappled condition (escape DC 12). While Grappled, the target has the Restrained condition."
 },
 "Deer": {
  "unlock": 2,
  "speed": "50 ft.",
  "ac": 13,
  "scores": [
   11,
   16,
   11,
   2,
   14,
   5
  ],
  "saves": [
   0,
   3,
   0,
   -4,
   2,
   -3
  ],
  "skills": {
   "Initiative": 3,
   "Perception": 4
  },
  "text": "Medium Beast, Unaligned\n\nAC 13 · Initiative +3 (13)\nHP 4 (1d8)\nSpeed 50 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 11 | +0 | +0 |\n| Dex | 16 | +3 | +3 |\n| Con | 11 | +0 | +0 |\n| Int | 2 | -4 | -4 |\n| Wis | 14 | +2 | +2 |\n| Cha | 5 | -3 | -3 |\n\nSkills Perception +4\nSenses Darkvision 60 ft.; Passive Perception 14\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nAgile. The deer doesn’t provoke an Opportunity Attack when it moves out of an enemy’s reach.\n\n### Actions\n\nRam. Melee Attack Roll: +2, reach 5 ft. Hit: 2 (1d4) Bludgeoning damage."
 },
 "Dire Wolf": {
  "unlock": 8,
  "speed": "50 ft.",
  "ac": 14,
  "scores": [
   17,
   15,
   15,
   3,
   12,
   7
  ],
  "saves": [
   3,
   2,
   2,
   -4,
   1,
   -2
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 5,
   "Stealth": 4
  },
  "text": "Large Beast, Unaligned\n\nAC 14 · Initiative +2 (12)\nHP 22 (3d10 + 6)\nSpeed 50 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 17 | +3 | +3 |\n| Dex | 15 | +2 | +2 |\n| Con | 15 | +2 | +2 |\n| Int | 3 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 7 | -2 | -2 |\n\nSkills Perception +5, Stealth +4\nSenses Darkvision 60 ft.; Passive Perception 15\nLanguages None\nCR 1 (XP 200; PB +2)\n\n### Traits\n\nPack Tactics. The wolf has Advantage on an attack roll against a creature if at least one of the wolf’s allies is within 5 feet of the creature and the ally doesn’t have the Incapacitated condition.\n\n### Actions\n\nBite. Melee Attack Roll: +5, reach 5 ft. Hit: 8 (1d10 + 3) Piercing damage. If the target is a Large or smaller creature, it has the Prone condition."
 },
 "Draft Horse": {
  "unlock": 2,
  "speed": "40 ft.",
  "ac": 10,
  "scores": [
   18,
   10,
   15,
   2,
   11,
   7
  ],
  "saves": [
   4,
   0,
   2,
   -4,
   0,
   -2
  ],
  "skills": {
   "Initiative": 0
  },
  "text": "Large Beast, Unaligned\n\nAC 10 · Initiative +0 (10)\nHP 15 (2d10 + 4)\nSpeed 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 18 | +4 | +4 |\n| Dex | 10 | +0 | +0 |\n| Con | 15 | +2 | +2 |\n| Int | 2 | -4 | -4 |\n| Wis | 11 | +0 | +0 |\n| Cha | 7 | -2 | -2 |\n\nSenses Passive Perception 10\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Actions\n\nHooves. Melee Attack Roll: +6, reach 5 ft. Hit: 6 (1d4 + 4) Bludgeoning damage."
 },
 "Eagle": {
  "unlock": 8,
  "speed": "10 ft., Fly 60 ft.",
  "ac": 12,
  "scores": [
   6,
   15,
   12,
   2,
   14,
   7
  ],
  "saves": [
   -2,
   2,
   1,
   -4,
   2,
   -2
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 6
  },
  "text": "Small Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 4 (1d6 + 1)\nSpeed 10 ft., Fly 60 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 6 | -2 | -2 |\n| Dex | 15 | +2 | +2 |\n| Con | 12 | +1 | +1 |\n| Int | 2 | -4 | -4 |\n| Wis | 14 | +2 | +2 |\n| Cha | 7 | -2 | -2 |\n\nSkills Perception +6\nSenses Passive Perception 16\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Actions\n\nTalons. Melee Attack Roll: +4, reach 5 feet. Hit: 4 (1d4 + 2) Slashing damage."
 },
 "Elk": {
  "unlock": 2,
  "speed": "50 ft.",
  "ac": 10,
  "scores": [
   16,
   10,
   11,
   2,
   10,
   6
  ],
  "saves": [
   3,
   0,
   0,
   -4,
   0,
   -2
  ],
  "skills": {
   "Initiative": 0,
   "Perception": 2
  },
  "text": "Large Beast, Unaligned\n\nAC 10 · Initiative +0 (10)\nHP 11 (2d10)\nSpeed 50 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 16 | +3 | +3 |\n| Dex | 10 | +0 | +0 |\n| Con | 11 | +0 | +0 |\n| Int | 2 | -4 | -4 |\n| Wis | 10 | +0 | +0 |\n| Cha | 6 | -2 | -2 |\n\nSkills Perception +2\nSenses Darkvision 60 ft.; Passive Perception 12\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Actions\n\nRam. Melee Attack Roll: +5, reach 5 ft. Hit: 6 (1d6 + 3) Bludgeoning damage. If the target is a Large or smaller creature and the elk moved 20+ feet straight toward it immediately before the hit, the target takes an extra 3 (1d6) Bludgeoning damage and has the Prone condition."
 },
 "Frog": {
  "unlock": 2,
  "speed": "20 ft., Swim 20 ft.",
  "ac": 11,
  "scores": [
   1,
   13,
   8,
   1,
   8,
   3
  ],
  "saves": [
   -5,
   1,
   -1,
   -5,
   -1,
   -4
  ],
  "skills": {
   "Initiative": 1,
   "Perception": 1,
   "Stealth": 3
  },
  "text": "Tiny Beast, Unaligned\n\nAC 11 · Initiative +1 (11)\nHP 1 (1d4 - 1)\nSpeed 20 ft., Swim 20 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 1 | -5 | -5 |\n| Dex | 13 | +1 | +1 |\n| Con | 8 | -1 | -1 |\n| Int | 1 | -5 | -5 |\n| Wis | 8 | -1 | -1 |\n| Cha | 3 | -4 | -4 |\n\nSkills Perception +1, Stealth +3\nSenses Darkvision 30 ft.; Passive Perception 11\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nAmphibious. The frog can breathe air and water.\n\nStanding Leap. The frog’s Long Jump is up to 10 feet and its High Jump is up to 5 feet with or without a running start.\n\n### Actions\n\nBite. Melee Attack Roll: +3, reach 5 ft. Hit: 1 Piercing damage."
 },
 "Giant Badger": {
  "unlock": 2,
  "speed": "30 ft., Burrow 10 ft.",
  "ac": 13,
  "scores": [
   13,
   10,
   17,
   2,
   12,
   5
  ],
  "saves": [
   1,
   0,
   3,
   -4,
   1,
   -3
  ],
  "skills": {
   "Initiative": 0,
   "Perception": 3
  },
  "text": "Medium Beast, Unaligned\n\nAC 13 · Initiative +0 (10)\nHP 15 (2d8 + 6)\nSpeed 30 ft., Burrow 10 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 13 | +1 | +1 |\n| Dex | 10 | +0 | +0 |\n| Con | 17 | +3 | +3 |\n| Int | 2 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 5 | -3 | -3 |\n\nSkills Perception +3\nResistances Poison\nSenses Darkvision 60 ft.; Passive Perception 13\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Actions\n\nBite. Melee Attack Roll: +3, reach 5 ft. Hit: 6 (2d4 + 1) Piercing damage."
 },
 "Giant Bat": {
  "unlock": 8,
  "speed": "10 ft., Fly 60 ft.",
  "ac": 13,
  "scores": [
   15,
   16,
   11,
   2,
   12,
   6
  ],
  "saves": [
   2,
   3,
   0,
   -4,
   1,
   -2
  ],
  "skills": {
   "Initiative": 3
  },
  "text": "Large Beast, Unaligned\n\nAC 13 · Initiative +3 (13)\nHP 22 (4d10)\nSpeed 10 ft., Fly 60 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 15 | +2 | +2 |\n| Dex | 16 | +3 | +3 |\n| Con | 11 | +0 | +0 |\n| Int | 2 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 6 | -2 | -2 |\n\nSenses Blindsight 120 ft.; Passive Perception 11\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Actions\n\nBite. Melee Attack Roll: +5, reach 5 ft. Hit: 6 (1d6 + 3) Piercing damage."
 },
 "Giant Centipede": {
  "unlock": 2,
  "speed": "30 ft., Climb 30 ft.",
  "ac": 14,
  "scores": [
   5,
   14,
   12,
   1,
   7,
   3
  ],
  "saves": [
   -3,
   2,
   1,
   -5,
   -2,
   -4
  ],
  "skills": {
   "Initiative": 2
  },
  "text": "Small Beast, Unaligned\n\nAC 14 · Initiative +2 (12)\nHP 9 (2d6 + 2)\nSpeed 30 ft., Climb 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 5 | -3 | -3 |\n| Dex | 14 | +2 | +2 |\n| Con | 12 | +1 | +1 |\n| Int | 1 | -5 | -5 |\n| Wis | 7 | -2 | -2 |\n| Cha | 3 | -4 | -4 |\n\nSenses Blindsight 30 ft.; Passive Perception 8\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Actions\n\nBite. Melee Attack Roll: +4, reach 5 ft. Hit: 4 (1d4 + 2) Piercing damage, and the target has the Poisoned condition until the start of the centipede’s next turn."
 },
 "Giant Crab": {
  "unlock": 2,
  "speed": "30 ft., Swim 30 ft.",
  "ac": 15,
  "scores": [
   13,
   13,
   11,
   1,
   9,
   3
  ],
  "saves": [
   1,
   1,
   0,
   -5,
   -1,
   -4
  ],
  "skills": {
   "Initiative": 1,
   "Stealth": 3
  },
  "text": "Medium Beast, Unaligned\n\nAC 15 · Initiative +1 (11)\nHP 13 (3d8)\nSpeed 30 ft., Swim 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 13 | +1 | +1 |\n| Dex | 13 | +1 | +1 |\n| Con | 11 | +0 | +0 |\n| Int | 1 | -5 | -5 |\n| Wis | 9 | -1 | -1 |\n| Cha | 3 | -4 | -4 |\n\nSkills Stealth +3\nSenses Blindsight 30 ft.; Passive Perception 9\nLanguages None\nCR ⅛ (XP 25; PB +2)\n\n### Traits\n\nAmphibious. The crab can breathe air and water.\n\n### Actions\n\nClaw. Melee Attack Roll: +3, reach 5 ft. Hit: 4 (1d6 + 1) Bludgeoning damage. If the target is a Medium or smaller creature, it has the Grappled condition (escape DC 11) from one of two claws."
 },
 "Giant Fire Beetle": {
  "unlock": 2,
  "speed": "30 ft., Climb 30 ft.",
  "ac": 13,
  "scores": [
   8,
   10,
   12,
   1,
   7,
   3
  ],
  "saves": [
   -1,
   0,
   1,
   -5,
   -2,
   -4
  ],
  "skills": {
   "Initiative": 0
  },
  "text": "Small Beast, Unaligned\n\nAC 13 · Initiative +0 (10)\nHP 4 (1d6 + 1)\nSpeed 30 ft., Climb 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 8 | -1 | -1 |\n| Dex | 10 | +0 | +0 |\n| Con | 12 | +1 | +1 |\n| Int | 1 | -5 | -5 |\n| Wis | 7 | -2 | -2 |\n| Cha | 3 | -4 | -4 |\n\nResistances Fire\nSenses Blindsight 30 ft.; Passive Perception 8\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nIllumination. The beetle sheds Bright Light in a 10-foot radius and Dim Light for an additional 10 feet.\n\n### Actions\n\nBite. Melee Attack Roll: +1, reach 5 ft. Hit: 1 Fire damage."
 },
 "Giant Frog": {
  "unlock": 2,
  "speed": "30 ft., Swim 30 ft.",
  "ac": 11,
  "scores": [
   12,
   13,
   11,
   2,
   10,
   3
  ],
  "saves": [
   1,
   1,
   0,
   -4,
   0,
   -4
  ],
  "skills": {
   "Initiative": 1,
   "Perception": 2,
   "Stealth": 4
  },
  "text": "Medium Beast, Unaligned\n\nAC 11 · Initiative +1 (11)\nHP 18 (4d8)\nSpeed 30 ft., Swim 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 12 | +1 | +1 |\n| Dex | 13 | +1 | +1 |\n| Con | 11 | +0 | +0 |\n| Int | 2 | -4 | -4 |\n| Wis | 10 | +0 | +0 |\n| Cha | 3 | -4 | -4 |\n\nSkills Perception +2, Stealth +4\nSenses Darkvision 30 ft.; Passive Perception 12\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Traits\n\nAmphibious. The frog can breathe air and water.\n\nStanding Leap. The frog’s Long Jump is up to 20 feet and its High Jump is up to 10 feet with or without a running start.\n\n### Actions\n\nBite. Melee Attack Roll: +3, reach 5 ft. Hit: 5 (1d6 + 2) Piercing damage. If the target is a Medium or smaller creature, it has the Grappled condition (escape DC 11).\n\nSwallow. The frog swallows a Small or smaller target it is grappling. While swallowed, the target isn’t Grappled but has the Blinded and Restrained conditions, and it has Total Cover against attacks and other effects outside the frog. While swallowing the target, the frog can’t use Bite, and if the frog dies, the swallowed target is no longer Restrained and can escape from the corpse using 5 feet of movement, exiting with the Prone condition. At the end of the frog’s next turn, the swallowed target takes 5 (2d4) Acid damage. If that damage doesn’t kill it, the frog disgorges it, causing it to exit Prone."
 },
 "Giant Goat": {
  "unlock": 4,
  "speed": "40 ft., Climb 30 ft.",
  "ac": 11,
  "scores": [
   17,
   13,
   12,
   3,
   12,
   6
  ],
  "saves": [
   5,
   1,
   1,
   -4,
   1,
   -2
  ],
  "skills": {
   "Initiative": 1,
   "Perception": 3
  },
  "text": "Large Beast, Unaligned\n\nAC 11 · Initiative +1 (11)\nHP 19 (3d10 + 3)\nSpeed 40 ft., Climb 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 17 | +3 | +5 |\n| Dex | 13 | +1 | +1 |\n| Con | 12 | +1 | +1 |\n| Int | 3 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 6 | -2 | -2 |\n\nSkills Perception +3\nSenses Darkvision 60 ft.; Passive Perception 13\nLanguages None\nCR ½ (XP 100; PB +2)\n\n### Actions\n\nRam. Melee Attack Roll: +5, reach 5 ft. Hit: 6 (1d6 + 3) Bludgeoning damage. If the target is a Large or smaller creature and the goat moved 20+ feet straight toward it immediately before the hit, the target takes an extra 5 (2d4) Bludgeoning damage and has the Prone condition."
 },
 "Giant Hyena": {
  "unlock": 8,
  "speed": "50 ft.",
  "ac": 12,
  "scores": [
   16,
   14,
   14,
   2,
   12,
   7
  ],
  "saves": [
   3,
   2,
   2,
   -4,
   1,
   -2
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 3
  },
  "text": "Large Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 45 (6d10 + 12)\nSpeed 50 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 16 | +3 | +3 |\n| Dex | 14 | +2 | +2 |\n| Con | 14 | +2 | +2 |\n| Int | 2 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 7 | -2 | -2 |\n\nSkills Perception +3\nSenses Darkvision 60 ft.; Passive Perception 13\nLanguages None\nCR 1 (XP 200; PB +2)\n\n### Actions\n\nBite. Melee Attack Roll: +5, reach 5 ft. Hit: 10 (2d6 + 3) Piercing damage.\n\n### Bonus Actions\n\nRampage (1/Day). Immediately after dealing damage to a creature that was already Bloodied, the hyena can move up to half its Speed, and it makes one Bite attack."
 },
 "Giant Lizard": {
  "unlock": 2,
  "speed": "40 ft., Climb 40 ft.",
  "ac": 12,
  "scores": [
   15,
   12,
   13,
   2,
   10,
   5
  ],
  "saves": [
   2,
   3,
   1,
   -4,
   0,
   -3
  ],
  "skills": {
   "Initiative": 1
  },
  "text": "Large Beast, Unaligned\n\nAC 12 · Initiative +1 (11)\nHP 19 (3d10 + 3)\nSpeed 40 ft., Climb 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 15 | +2 | +2 |\n| Dex | 12 | +1 | +3 |\n| Con | 13 | +1 | +1 |\n| Int | 2 | -4 | -4 |\n| Wis | 10 | +0 | +0 |\n| Cha | 5 | -3 | -3 |\n\nSenses Darkvision 60 ft.; Passive Perception 10\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Traits\n\nSpider Climb. The lizard can climb difficult surfaces, including along ceilings, without needing to make an ability check.\n\n### Actions\n\nBite. Melee Attack Roll: +4, reach 5 ft. Hit: 6 (1d8 + 2) Piercing damage."
 },
 "Giant Octopus": {
  "unlock": 8,
  "speed": "10 ft., Swim 60 ft.",
  "ac": 11,
  "scores": [
   17,
   13,
   13,
   5,
   10,
   4
  ],
  "saves": [
   3,
   1,
   1,
   -3,
   0,
   -3
  ],
  "skills": {
   "Initiative": 1,
   "Perception": 4,
   "Stealth": 5
  },
  "text": "Large Beast, Unaligned\n\nAC 11 · Initiative +1 (11)\nHP 45 (7d10 + 7)\nSpeed 10 ft., Swim 60 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 17 | +3 | +3 |\n| Dex | 13 | +1 | +1 |\n| Con | 13 | +1 | +1 |\n| Int | 5 | -3 | -3 |\n| Wis | 10 | +0 | +0 |\n| Cha | 4 | -3 | -3 |\n\nSkills Perception +4, Stealth +5\nSenses Darkvision 60 ft.; Passive Perception 14\nLanguages None\nCR 1 (XP 200; PB +2)\n\n### Traits\n\nWater Breathing. The octopus can breathe only underwater. It can hold its breath for 1 hour outside water.\n\n### Actions\n\nTentacles. Melee Attack Roll: +5, reach 10 ft. Hit: 10 (2d6 + 3) Bludgeoning damage. If the target is a Medium or smaller creature, it has the Grappled condition (escape DC 13) from all eight tentacles. While Grappled, the target has the Restrained condition.\n\n### Reactions\n\nInk Cloud (1/Day). Trigger: The octopus takes damage while underwater. Response: The octopus releases ink that fills a 10-foot Cube centered on itself, and the octopus moves up to its Swim Speed. The Cube is Heavily Obscured for 1 minute or until a strong current or similar effect disperses the ink."
 },
 "Giant Rat": {
  "unlock": 2,
  "speed": "30 ft., Climb 30 ft.",
  "ac": 13,
  "scores": [
   7,
   16,
   11,
   2,
   10,
   4
  ],
  "saves": [
   -2,
   5,
   0,
   -4,
   0,
   -3
  ],
  "skills": {
   "Initiative": 3,
   "Perception": 2
  },
  "text": "Small Beast, Unaligned\n\nAC 13 · Initiative +3 (13)\nHP 7 (2d6)\nSpeed 30 ft., Climb 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 7 | -2 | -2 |\n| Dex | 16 | +3 | +5 |\n| Con | 11 | +0 | +0 |\n| Int | 2 | -4 | -4 |\n| Wis | 10 | +0 | +0 |\n| Cha | 4 | -3 | -3 |\n\nSkills Perception +2\nSenses Darkvision 60 ft.; Passive Perception 12\nLanguages None\nCR ⅛ (XP 25; PB +2)\n\n### Traits\n\nPack Tactics. The rat has Advantage on an attack roll against a creature if at least one of the rat’s allies is within 5 feet of the creature and the ally doesn’t have the Incapacitated condition.\n\n### Actions\n\nBite. Melee Attack Roll: +5, reach 5 feet. Hit: 5 (1d4 + 3) Piercing damage."
 },
 "Giant Seahorse": {
  "unlock": 4,
  "speed": "5 ft., Swim 40 ft.",
  "ac": 14,
  "scores": [
   15,
   12,
   11,
   2,
   12,
   5
  ],
  "saves": [
   2,
   1,
   0,
   -4,
   1,
   -3
  ],
  "skills": {
   "Initiative": 1
  },
  "text": "Large Beast, Unaligned\n\nAC 14 · Initiative +1 (11)\nHP 16 (3d10)\nSpeed 5 ft., Swim 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 15 | +2 | +2 |\n| Dex | 12 | +1 | +1 |\n| Con | 11 | +0 | +0 |\n| Int | 2 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 5 | -3 | -3 |\n\nSenses Passive Perception 11\nLanguages None\nCR ½ (XP 100; PB +2)\n\n### Traits\n\nWater Breathing. The seahorse can breathe only underwater.\n\n### Actions\n\nRam. Melee Attack Roll: +4, reach 5 ft. Hit: 9 (2d6 + 2) Bludgeoning damage, or 11 (2d8 + 2) Bludgeoning damage if the seahorse moved 20+ feet straight toward the target immediately before the hit.\n\n### Bonus Actions\n\nBubble Dash. While underwater, the seahorse moves up to half its Swim Speed without provoking Opportunity Attacks."
 },
 "Giant Spider": {
  "unlock": 8,
  "speed": "30 ft., Climb 30 ft.",
  "ac": 14,
  "scores": [
   14,
   16,
   12,
   2,
   11,
   4
  ],
  "saves": [
   2,
   3,
   1,
   -4,
   0,
   -3
  ],
  "skills": {
   "Initiative": 3,
   "Perception": 4,
   "Stealth": 7
  },
  "text": "Large Beast, Unaligned\n\nAC 14 · Initiative +3 (13)\nHP 26 (4d10 + 4)\nSpeed 30 ft., Climb 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 14 | +2 | +2 |\n| Dex | 16 | +3 | +3 |\n| Con | 12 | +1 | +1 |\n| Int | 2 | -4 | -4 |\n| Wis | 11 | +0 | +0 |\n| Cha | 4 | -3 | -3 |\n\nSkills Perception +4, Stealth +7\nSenses Darkvision 60 ft.; Passive Perception 14\nLanguages None\nCR 1 (XP 200; PB +2)\n\n### Traits\n\nSpider Climb. The spider can climb difficult surfaces, including along ceilings, without needing to make an ability check.\n\nWeb Walker. The spider ignores movement restrictions caused by webs, and it knows the location of any other creature in contact with the same web.\n\n### Actions\n\nBite. Melee Attack Roll: +5, reach 5 ft. Hit: 7 (1d8 + 3) Piercing damage plus 7 (2d6) Poison damage.\n\nWeb (Recharge 5–6). Dexterity Saving Throw: DC 13, one creature the spider can see within 60 feet. Failure: The target has the Restrained condition until the web is destroyed (AC 10; HP 5; Vulnerability to Fire damage; Immunity to Poison and Psychic damage)."
 },
 "Giant Toad": {
  "unlock": 8,
  "speed": "30 ft., Swim 30 ft.",
  "ac": 11,
  "scores": [
   15,
   13,
   13,
   2,
   10,
   3
  ],
  "saves": [
   2,
   1,
   1,
   -4,
   0,
   -4
  ],
  "skills": {
   "Initiative": 1
  },
  "text": "Large Beast, Unaligned\n\nAC 11 · Initiative +1 (11)\nHP 39 (6d10 + 6)\nSpeed 30 ft., Swim 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 15 | +2 | +2 |\n| Dex | 13 | +1 | +1 |\n| Con | 13 | +1 | +1 |\n| Int | 2 | -4 | -4 |\n| Wis | 10 | +0 | +0 |\n| Cha | 3 | -4 | -4 |\n\nSenses Darkvision 60 ft.; Passive Perception 10\nLanguages None\nCR 1 (XP 200; PB +2)\n\n### Traits\n\nAmphibious. The toad can breathe air and water.\n\nStanding Leap. The toad’s Long Jump is up to 20 feet and its High Jump is up to 10 feet with or without a running start.\n\n### Actions\n\nBite. Melee Attack Roll: +4, reach 5 ft. Hit: 5 (1d6 + 2) Piercing damage plus 5 (2d4) Poison damage. If the target is a Medium or smaller creature, it has the Grappled condition (escape DC 12).\n\nSwallow. The toad swallows a Medium or smaller target it is grappling. While swallowed, the target isn’t Grappled but has the Blinded and Restrained conditions, and it has Total Cover against attacks and other effects outside the toad. In addition, the target takes 10 (3d6) Acid damage at the end of each of the toad’s turns. The toad can have only one target swallowed at a time, and it can’t use Bite while it has a swallowed target. If the toad dies, a swallowed creature is no longer Restrained and can escape from the corpse using 5 feet of movement, exiting with the Prone condition."
 },
 "Giant Venomous Snake": {
  "unlock": 2,
  "speed": "40 ft., Swim 40 ft.",
  "ac": 14,
  "scores": [
   10,
   18,
   13,
   2,
   10,
   3
  ],
  "saves": [
   0,
   4,
   1,
   -4,
   0,
   -4
  ],
  "skills": {
   "Initiative": 4,
   "Perception": 2
  },
  "text": "Medium Beast, Unaligned\n\nAC 14 · Initiative +4 (14)\nHP 11 (2d8 + 2)\nSpeed 40 ft., Swim 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 10 | +0 | +0 |\n| Dex | 18 | +4 | +4 |\n| Con | 13 | +1 | +1 |\n| Int | 2 | -4 | -4 |\n| Wis | 10 | +0 | +0 |\n| Cha | 3 | -4 | -4 |\n\nSkills Perception +2\nSenses Blindsight 10 ft.; Passive Perception 12\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Actions\n\nBite. Melee Attack Roll: +6, reach 10 ft. Hit: 6 (1d4 + 4) Piercing damage plus 4 (1d8) Poison damage."
 },
 "Giant Wasp": {
  "unlock": 8,
  "speed": "10 ft., Fly 50 ft.",
  "ac": 13,
  "scores": [
   10,
   14,
   10,
   1,
   10,
   3
  ],
  "saves": [
   0,
   2,
   0,
   -5,
   0,
   -4
  ],
  "skills": {
   "Initiative": 2
  },
  "text": "Medium Beast, Unaligned\n\nAC 13 · Initiative +2 (12)\nHP 22 (5d8)\nSpeed 10 ft., Fly 50 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 10 | +0 | +0 |\n| Dex | 14 | +2 | +2 |\n| Con | 10 | +0 | +0 |\n| Int | 1 | -5 | -5 |\n| Wis | 10 | +0 | +0 |\n| Cha | 3 | -4 | -4 |\n\nSenses Passive Perception 10\nLanguages None\nCR ½ (XP 100; PB +2)\n\n### Traits\n\nFlyby. The wasp doesn’t provoke an Opportunity Attack when it flies out of an enemy’s reach.\n\n### Actions\n\nSting. Melee Attack Roll: +4, reach 5 ft. Hit: 5 (1d6 + 2) Piercing damage plus 5 (2d4) Poison damage."
 },
 "Giant Weasel": {
  "unlock": 2,
  "speed": "40 ft., Climb 30 ft.",
  "ac": 13,
  "scores": [
   11,
   17,
   10,
   4,
   12,
   5
  ],
  "saves": [
   0,
   3,
   0,
   -3,
   1,
   -3
  ],
  "skills": {
   "Initiative": 3,
   "Acrobatics": 5,
   "Perception": 3,
   "Stealth": 5
  },
  "text": "Medium Beast, Unaligned\n\nAC 13 · Initiative +3 (13)\nHP 9 (2d8)\nSpeed 40 ft., Climb 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 11 | +0 | +0 |\n| Dex | 17 | +3 | +3 |\n| Con | 10 | +0 | +0 |\n| Int | 4 | -3 | -3 |\n| Wis | 12 | +1 | +1 |\n| Cha | 5 | -3 | -3 |\n\nSkills Acrobatics +5, Perception +3, Stealth +5\nSenses Darkvision 60 ft.; Passive Perception 13\nLanguages None\nCR ⅛ (XP 25; PB +2)\n\n### Actions\n\nBite. Melee Attack Roll: +5, reach 5 ft. Hit: 5 (1d4 + 3) Piercing damage."
 },
 "Giant Wolf Spider": {
  "unlock": 2,
  "speed": "40 ft., Climb 40 ft.",
  "ac": 13,
  "scores": [
   12,
   16,
   13,
   3,
   12,
   4
  ],
  "saves": [
   1,
   3,
   1,
   -4,
   1,
   -3
  ],
  "skills": {
   "Initiative": 3,
   "Perception": 3,
   "Stealth": 7
  },
  "text": "Medium Beast, Unaligned\n\nAC 13 · Initiative +3 (13)\nHP 11 (2d8 + 2)\nSpeed 40 ft., Climb 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 12 | +1 | +1 |\n| Dex | 16 | +3 | +3 |\n| Con | 13 | +1 | +1 |\n| Int | 3 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 4 | -3 | -3 |\n\nSkills Perception +3, Stealth +7\nSenses Blindsight 10 ft., Darkvision 60 ft.; Passive Perception 13\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Traits\n\nSpider Climb. The spider can climb difficult surfaces, including along ceilings, without needing to make an ability check.\n\n### Actions\n\nBite. Melee Attack Roll: +5, reach 5 ft. Hit: 5 (1d4 + 3) Piercing damage plus 5 (2d4) Poison damage."
 },
 "Goat": {
  "unlock": 2,
  "speed": "40 ft., Climb 30 ft.",
  "ac": 10,
  "scores": [
   11,
   10,
   11,
   2,
   10,
   5
  ],
  "saves": [
   2,
   0,
   0,
   -4,
   0,
   -3
  ],
  "skills": {
   "Initiative": 0,
   "Perception": 2
  },
  "text": "Medium Beast, Unaligned\n\nAC 10 · Initiative +0 (10)\nHP 4 (1d8)\nSpeed 40 ft., Climb 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 11 | +0 | +2 |\n| Dex | 10 | +0 | +0 |\n| Con | 11 | +0 | +0 |\n| Int | 2 | -4 | -4 |\n| Wis | 10 | +0 | +0 |\n| Cha | 5 | -3 | -3 |\n\nSkills Perception +2\nSenses Darkvision 60 ft.; Passive Perception 12\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Actions\n\nRam. Melee Attack Roll: +2, reach 5 ft. Hit: 1 Bludgeoning damage, or 2 (1d4) Bludgeoning damage if the goat moved 20+ feet straight toward the target immediately before the hit."
 },
 "Hawk": {
  "unlock": 8,
  "speed": "10 ft., Fly 60 ft.",
  "ac": 13,
  "scores": [
   5,
   16,
   8,
   2,
   14,
   6
  ],
  "saves": [
   -3,
   3,
   -1,
   -4,
   2,
   -2
  ],
  "skills": {
   "Initiative": 3,
   "Perception": 6
  },
  "text": "Tiny Beast, Unaligned\n\nAC 13 · Initiative +3 (13)\nHP 1 (1d4 - 1)\nSpeed 10 ft., Fly 60 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 5 | -3 | -3 |\n| Dex | 16 | +3 | +3 |\n| Con | 8 | -1 | -1 |\n| Int | 2 | -4 | -4 |\n| Wis | 14 | +2 | +2 |\n| Cha | 6 | -2 | -2 |\n\nSkills Perception +6\nSenses Passive Perception 16\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Actions\n\nTalons. Melee Attack Roll: +5, reach 5 ft. Hit: 1 Slashing damage."
 },
 "Hyena": {
  "unlock": 2,
  "speed": "50 ft.",
  "ac": 11,
  "scores": [
   11,
   13,
   12,
   2,
   12,
   5
  ],
  "saves": [
   0,
   1,
   1,
   -4,
   1,
   -3
  ],
  "skills": {
   "Initiative": 1,
   "Perception": 3
  },
  "text": "Medium Beast, Unaligned\n\nAC 11 · Initiative +1 (11)\nHP 5 (1d8 + 1)\nSpeed 50 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 11 | +0 | +0 |\n| Dex | 13 | +1 | +1 |\n| Con | 12 | +1 | +1 |\n| Int | 2 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 5 | -3 | -3 |\n\nSkills Perception +3\nSenses Darkvision 60 ft.; Passive Perception 13\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nPack Tactics. The hyena has Advantage on an attack roll against a creature if at least one of the hyena’s allies is within 5 feet of the creature and the ally doesn’t have the Incapacitated condition.\n\n### Actions\n\nBite. Melee Attack Roll: +2, reach 5 ft. Hit: 3 (1d6) Piercing damage."
 },
 "Jackal": {
  "unlock": 2,
  "speed": "40 ft.",
  "ac": 12,
  "scores": [
   8,
   15,
   11,
   3,
   12,
   6
  ],
  "saves": [
   -1,
   2,
   0,
   -4,
   1,
   -2
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 5,
   "Stealth": 4
  },
  "text": "Small Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 3 (1d6)\nSpeed 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 8 | -1 | -1 |\n| Dex | 15 | +2 | +2 |\n| Con | 11 | +0 | +0 |\n| Int | 3 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 6 | -2 | -2 |\n\nSkills Perception +5, Stealth +4\nSenses Darkvision 90 ft.; Passive Perception 15\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Actions\n\nBite. Melee Attack Roll: +1, reach 5 ft. Hit: 1 (1d4 – 1) Piercing damage."
 },
 "Lion": {
  "unlock": 8,
  "speed": "50 ft.",
  "ac": 12,
  "scores": [
   17,
   15,
   11,
   3,
   12,
   8
  ],
  "saves": [
   3,
   2,
   0,
   -4,
   1,
   -1
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 3,
   "Stealth": 4
  },
  "text": "Large Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 22 (4d10)\nSpeed 50 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 17 | +3 | +3 |\n| Dex | 15 | +2 | +2 |\n| Con | 11 | +0 | +0 |\n| Int | 3 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 8 | -1 | -1 |\n\nSkills Perception +3, Stealth +4\nSenses Darkvision 60 ft.; Passive Perception 13\nLanguages None\nCR 1 (XP 200; PB +2)\n\n### Traits\n\nPack Tactics. The lion has Advantage on an attack roll against a creature if at least one of the lion’s allies is within 5 feet of the creature and the ally doesn’t have the Incapacitated condition.\n\nRunning Leap. With a 10-foot running start, the lion can Long Jump up to 25 feet.\n\n### Actions\n\nMultiattack. The lion makes two Rend attacks. It can replace one attack with a use of Roar.\n\nRend. Melee Attack Roll: +5, reach 5 ft. Hit: 7 (1d8 + 3) Slashing damage.\n\nRoar. Wisdom Saving Throw: DC 11, one creature within 15 feet. Failure: The target has the Frightened condition until the start of the lion’s next turn."
 },
 "Lizard": {
  "unlock": 2,
  "speed": "20 ft., Climb 20 ft.",
  "ac": 10,
  "scores": [
   2,
   11,
   10,
   1,
   8,
   3
  ],
  "saves": [
   -4,
   0,
   0,
   -5,
   -1,
   -4
  ],
  "skills": {
   "Initiative": 0
  },
  "text": "Tiny Beast, Unaligned\n\nAC 10 · Initiative +0 (10)\nHP 2 (1d4)\nSpeed 20 ft., Climb 20 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 2 | -4 | -4 |\n| Dex | 11 | +0 | +0 |\n| Con | 10 | +0 | +0 |\n| Int | 1 | -5 | -5 |\n| Wis | 8 | -1 | -1 |\n| Cha | 3 | -4 | -4 |\n\nSenses Darkvision 30 ft.; Passive Perception 9\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nSpider Climb. The lizard can climb difficult surfaces, including along ceilings, without needing to make an ability check.\n\n### Actions\n\nBite. Melee Attack Roll: +2, reach 5 ft. Hit: 1 Piercing damage."
 },
 "Mastiff": {
  "unlock": 2,
  "speed": "40 ft.",
  "ac": 12,
  "scores": [
   13,
   14,
   12,
   3,
   12,
   7
  ],
  "saves": [
   1,
   2,
   1,
   -4,
   3,
   -2
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 5
  },
  "text": "Medium Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 5 (1d8 + 1)\nSpeed 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 13 | +1 | +1 |\n| Dex | 14 | +2 | +2 |\n| Con | 12 | +1 | +1 |\n| Int | 3 | -4 | -4 |\n| Wis | 12 | +1 | +3 |\n| Cha | 7 | -2 | -2 |\n\nSkills Perception +5\nSenses Darkvision 60 ft.; Passive Perception 15\nLanguages None\nCR ⅛ (XP 25; PB +2)\n\n### Actions\n\nBite. Melee Attack Roll: +3, reach 5 ft. Hit: 4 (1d6 + 1) Piercing damage. If the target is a Medium or smaller creature, it has the Prone condition."
 },
 "Mule": {
  "unlock": 2,
  "speed": "40 ft.",
  "ac": 10,
  "scores": [
   14,
   10,
   13,
   2,
   10,
   5
  ],
  "saves": [
   4,
   0,
   1,
   -4,
   0,
   -3
  ],
  "skills": {
   "Initiative": 0
  },
  "text": "Medium Beast, Unaligned\n\nAC 10 · Initiative +0 (10)\nHP 11 (2d8 + 2)\nSpeed 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 14 | +2 | +4 |\n| Dex | 10 | +0 | +0 |\n| Con | 13 | +1 | +1 |\n| Int | 2 | -4 | -4 |\n| Wis | 10 | +0 | +0 |\n| Cha | 5 | -3 | -3 |\n\nSenses Passive Perception 10\nLanguages None\nCR ⅛ (XP 25; PB +2)\n\n### Traits\n\nBeast of Burden. The mule counts as one size larger for the purpose of determining its carrying capacity.\n\n### Actions\n\nHooves. Melee Attack Roll: +4, reach 5 ft. Hit: 4 (1d4 + 2) Bludgeoning damage."
 },
 "Octopus": {
  "unlock": 2,
  "speed": "5 ft., Swim 30 ft.",
  "ac": 12,
  "scores": [
   4,
   15,
   11,
   3,
   10,
   4
  ],
  "saves": [
   -3,
   2,
   0,
   -4,
   0,
   -3
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 2,
   "Stealth": 6
  },
  "text": "Small Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 3 (1d6)\nSpeed 5 ft., Swim 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 4 | -3 | -3 |\n| Dex | 15 | +2 | +2 |\n| Con | 11 | +0 | +0 |\n| Int | 3 | -4 | -4 |\n| Wis | 10 | +0 | +0 |\n| Cha | 4 | -3 | -3 |\n\nSkills Perception +2, Stealth +6\nSenses Darkvision 30 ft.; Passive Perception 12\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nCompression. The octopus can move through a space as narrow as 1 inch without expending extra movement to do so.\n\nWater Breathing. The octopus can breathe only underwater.\n\n### Actions\n\nTentacles. Melee Attack Roll: +4, reach 5 ft. Hit: 1 Bludgeoning damage.\n\n### Reactions\n\nInk Cloud (1/Day). Trigger: A creature ends its turn within 5 feet of the octopus while underwater. Response: The octopus releases ink that fills a 5-foot Cube centered on itself, and the octopus moves up to its Swim Speed. The Cube is Heavily Obscured for 1 minute or until a strong current or similar effect disperses the ink."
 },
 "Owl": {
  "unlock": 8,
  "speed": "5 ft., Fly 60 ft.",
  "ac": 11,
  "scores": [
   3,
   13,
   8,
   2,
   12,
   7
  ],
  "saves": [
   -4,
   1,
   -1,
   -4,
   1,
   -2
  ],
  "skills": {
   "Initiative": 1,
   "Perception": 5,
   "Stealth": 5
  },
  "text": "Tiny Beast, Unaligned\n\nAC 11 · Initiative +1 (11)\nHP 1 (1d4 - 1)\nSpeed 5 ft., Fly 60 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 3 | -4 | -4 |\n| Dex | 13 | +1 | +1 |\n| Con | 8 | -1 | -1 |\n| Int | 2 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 7 | -2 | -2 |\n\nSkills Perception +5, Stealth +5\nSenses Darkvision 120 ft.; Passive Perception 15\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nFlyby. The owl doesn’t provoke an Opportunity Attack when it flies out of an enemy’s reach.\n\n### Actions\n\nTalons. Melee Attack Roll: +3, reach 5 ft. Hit: 1 Slashing damage."
 },
 "Panther": {
  "unlock": 2,
  "speed": "50 ft., Climb 40 ft.",
  "ac": 13,
  "scores": [
   14,
   16,
   10,
   3,
   14,
   7
  ],
  "saves": [
   2,
   3,
   0,
   -4,
   2,
   -2
  ],
  "skills": {
   "Initiative": 3,
   "Perception": 4,
   "Stealth": 7
  },
  "text": "Medium Beast, Unaligned\n\nAC 13 · Initiative +3 (13)\nHP 13 (3d8)\nSpeed 50 ft., Climb 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 14 | +2 | +2 |\n| Dex | 16 | +3 | +3 |\n| Con | 10 | +0 | +0 |\n| Int | 3 | -4 | -4 |\n| Wis | 14 | +2 | +2 |\n| Cha | 7 | -2 | -2 |\n\nSkills Perception +4, Stealth +7\nSenses Darkvision 60 ft.; Passive Perception 14\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Actions\n\nRend. Melee Attack Roll: +5, reach 5 ft. Hit: 6 (1d6 + 3) Slashing damage.\n\n### Bonus Actions\n\nNimble Escape. The panther takes the Disengage or Hide action."
 },
 "Piranha": {
  "unlock": 2,
  "speed": "5 ft., Swim 40 ft.",
  "ac": 13,
  "scores": [
   2,
   16,
   9,
   1,
   7,
   2
  ],
  "saves": [
   -4,
   3,
   -1,
   -5,
   -2,
   -4
  ],
  "skills": {
   "Initiative": 3
  },
  "text": "Tiny Beast, Unaligned\n\nAC 13 · Initiative +3 (13)\nHP 1 (1d4 - 1)\nSpeed 5 ft., Swim 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 2 | -4 | -4 |\n| Dex | 16 | +3 | +3 |\n| Con | 9 | -1 | -1 |\n| Int | 1 | -5 | -5 |\n| Wis | 7 | -2 | -2 |\n| Cha | 2 | -4 | -4 |\n\nSenses Darkvision 60 ft.; Passive Perception 8\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nWater Breathing. The piranha can breathe only underwater.\n\n### Actions\n\nBite. Melee Attack Roll: +5 (with Advantage if the target doesn’t have all its Hit Points), reach 5 ft. Hit: 1 Piercing damage."
 },
 "Pony": {
  "unlock": 2,
  "speed": "40 ft.",
  "ac": 10,
  "scores": [
   15,
   10,
   13,
   2,
   11,
   7
  ],
  "saves": [
   4,
   0,
   1,
   -4,
   0,
   -2
  ],
  "skills": {
   "Initiative": 0
  },
  "text": "Medium Beast, Unaligned\n\nAC 10 · Initiative +0 (10)\nHP 11 (2d8 + 2)\nSpeed 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 15 | +2 | +4 |\n| Dex | 10 | +0 | +0 |\n| Con | 13 | +1 | +1 |\n| Int | 2 | -4 | -4 |\n| Wis | 11 | +0 | +0 |\n| Cha | 7 | -2 | -2 |\n\nSenses Passive Perception 10\nLanguages None\nCR ⅛ (XP 25; PB +2)\n\n### Actions\n\nHooves. Melee Attack Roll: +4, reach 5 ft. Hit: 4 (1d4 + 2) Bludgeoning damage."
 },
 "Pteranodon": {
  "unlock": 8,
  "speed": "10 ft., Fly 60 ft.",
  "ac": 13,
  "scores": [
   12,
   15,
   10,
   2,
   9,
   5
  ],
  "saves": [
   1,
   2,
   0,
   -4,
   -1,
   -3
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 1
  },
  "text": "Medium Beast (Dinosaur), Unaligned\n\nAC 13 · Initiative +2 (12)\nHP 13 (3d8)\nSpeed 10 ft., Fly 60 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 12 | +1 | +1 |\n| Dex | 15 | +2 | +2 |\n| Con | 10 | +0 | +0 |\n| Int | 2 | -4 | -4 |\n| Wis | 9 | -1 | -1 |\n| Cha | 5 | -3 | -3 |\n\nSkills Perception +1\nSenses Passive Perception 11\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Traits\n\nFlyby. The pteranodon doesn’t provoke an Opportunity Attack when it flies out of an enemy’s reach.\n\n### Actions\n\nBite. Melee Attack Roll: +4, reach 5 ft. Hit: 6 (1d8 + 2) Piercing damage."
 },
 "Rat": {
  "unlock": 2,
  "speed": "20 ft., Climb 20 ft.",
  "ac": 10,
  "scores": [
   2,
   11,
   9,
   2,
   10,
   4
  ],
  "saves": [
   -4,
   0,
   -1,
   -4,
   0,
   -3
  ],
  "skills": {
   "Initiative": 0,
   "Perception": 2
  },
  "text": "Tiny Beast, Unaligned\n\nAC 10 · Initiative +0 (10)\nHP 1 (1d4 - 1)\nSpeed 20 ft., Climb 20 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 2 | -4 | -4 |\n| Dex | 11 | +0 | +0 |\n| Con | 9 | -1 | -1 |\n| Int | 2 | -4 | -4 |\n| Wis | 10 | +0 | +0 |\n| Cha | 4 | -3 | -3 |\n\nSkills Perception +2\nSenses Darkvision 30 ft.; Passive Perception 12\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nAgile. The rat doesn’t provoke an Opportunity Attack when it moves out of an enemy’s reach.\n\n### Actions\n\nBite. Melee Attack Roll: +2, reach 5 ft. Hit: 1 Piercing damage."
 },
 "Raven": {
  "unlock": 8,
  "speed": "10 ft., Fly 50 ft.",
  "ac": 12,
  "scores": [
   2,
   14,
   10,
   5,
   13,
   6
  ],
  "saves": [
   -4,
   2,
   0,
   -3,
   1,
   -2
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 3
  },
  "text": "Tiny Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 2 (1d4)\nSpeed 10 ft., Fly 50 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 2 | -4 | -4 |\n| Dex | 14 | +2 | +2 |\n| Con | 10 | +0 | +0 |\n| Int | 5 | -3 | -3 |\n| Wis | 13 | +1 | +1 |\n| Cha | 6 | -2 | -2 |\n\nSkills Perception +3\nSenses Passive Perception 13\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nMimicry. The raven can mimic simple sounds it has heard, such as a whisper or chitter. A hearer can discern the sounds are imitations with a successful DC 10 Wisdom (Insight) check.\n\n### Actions\n\nBeak. Melee Attack Roll: +4, reach 5 ft. Hit: 1 Piercing damage."
 },
 "Reef Shark": {
  "unlock": 4,
  "speed": "5 ft., Swim 30 ft.",
  "ac": 12,
  "scores": [
   14,
   15,
   13,
   1,
   10,
   4
  ],
  "saves": [
   2,
   2,
   1,
   -5,
   0,
   -3
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 2
  },
  "text": "Medium Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 22 (4d8 + 4)\nSpeed 5 ft., Swim 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 14 | +2 | +2 |\n| Dex | 15 | +2 | +2 |\n| Con | 13 | +1 | +1 |\n| Int | 1 | -5 | -5 |\n| Wis | 10 | +0 | +0 |\n| Cha | 4 | -3 | -3 |\n\nSkills Perception +2\nSenses Blindsight 30 ft.; Passive Perception 12\nLanguages None\nCR ½ (XP 100; PB +2)\n\n### Traits\n\nPack Tactics. The shark has Advantage on an attack roll against a creature if at least one of the shark’s allies is within 5 feet of the creature and the ally doesn’t have the Incapacitated condition.\n\nWater Breathing. The shark can breathe only underwater.\n\n### Actions\n\nBite. Melee Attack Roll: +4, reach 5 ft. Hit: 7 (2d4 + 2) Piercing damage."
 },
 "Riding Horse": {
  "unlock": 2,
  "speed": "60 ft.",
  "ac": 11,
  "scores": [
   16,
   13,
   12,
   2,
   11,
   7
  ],
  "saves": [
   3,
   1,
   1,
   -4,
   0,
   -2
  ],
  "skills": {
   "Initiative": 1
  },
  "text": "Large Beast, Unaligned\n\nAC 11 · Initiative +1 (11)\nHP 13 (2d10 + 2)\nSpeed 60 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 16 | +3 | +3 |\n| Dex | 13 | +1 | +1 |\n| Con | 12 | +1 | +1 |\n| Int | 2 | -4 | -4 |\n| Wis | 11 | +0 | +0 |\n| Cha | 7 | -2 | -2 |\n\nSenses Passive Perception 10\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Actions\n\nHooves. Melee Attack Roll: +5, reach 5 ft. Hit: 7 (1d8 + 3) Bludgeoning damage."
 },
 "Scorpion": {
  "unlock": 2,
  "speed": "10 ft.",
  "ac": 11,
  "scores": [
   2,
   11,
   8,
   1,
   8,
   2
  ],
  "saves": [
   -4,
   0,
   -1,
   -5,
   -1,
   -4
  ],
  "skills": {
   "Initiative": 0
  },
  "text": "Tiny Beast, Unaligned\n\nAC 11 · Initiative +0 (10)\nHP 1 (1d4 - 1)\nSpeed 10 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 2 | -4 | -4 |\n| Dex | 11 | +0 | +0 |\n| Con | 8 | -1 | -1 |\n| Int | 1 | -5 | -5 |\n| Wis | 8 | -1 | -1 |\n| Cha | 2 | -4 | -4 |\n\nSenses Blindsight 10 ft.; Passive Perception 9\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Actions\n\nSting. Melee Attack Roll: +2, reach 5 ft. Hit: 1 Piercing damage plus 3 (1d6) Poison damage."
 },
 "Seahorse": {
  "unlock": 2,
  "speed": "5 ft., Swim 20 ft.",
  "ac": 12,
  "scores": [
   1,
   12,
   8,
   1,
   10,
   2
  ],
  "saves": [
   -5,
   1,
   -1,
   -5,
   0,
   -4
  ],
  "skills": {
   "Initiative": 1,
   "Perception": 2,
   "Stealth": 5
  },
  "text": "Tiny Beast, Unaligned\n\nAC 12 · Initiative +1 (11)\nHP 1 (1d4 - 1)\nSpeed 5 ft., Swim 20 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 1 | -5 | -5 |\n| Dex | 12 | +1 | +1 |\n| Con | 8 | -1 | -1 |\n| Int | 1 | -5 | -5 |\n| Wis | 10 | +0 | +0 |\n| Cha | 2 | -4 | -4 |\n\nSkills Perception +2, Stealth +5\nSenses Passive Perception 12\nLanguages None\nCR 0 (XP 0; PB +2)\n\n### Traits\n\nWater Breathing. The seahorse can breathe only underwater.\n\n### Actions\n\nBubble Dash. While underwater, the seahorse moves up to its Swim Speed without provoking Opportunity Attacks."
 },
 "Spider": {
  "unlock": 2,
  "speed": "20 ft., Climb 20 ft.",
  "ac": 12,
  "scores": [
   2,
   14,
   8,
   1,
   10,
   2
  ],
  "saves": [
   -4,
   2,
   -1,
   -5,
   0,
   -4
  ],
  "skills": {
   "Initiative": 2,
   "Stealth": 4
  },
  "text": "Tiny Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 1 (1d4 - 1)\nSpeed 20 ft., Climb 20 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 2 | -4 | -4 |\n| Dex | 14 | +2 | +2 |\n| Con | 8 | -1 | -1 |\n| Int | 1 | -5 | -5 |\n| Wis | 10 | +0 | +0 |\n| Cha | 2 | -4 | -4 |\n\nSkills Stealth +4\nSenses Darkvision 30 ft.; Passive Perception 10\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nSpider Climb. The spider can climb difficult surfaces, including along ceilings, without needing to make an ability check.\n\nWeb Walker. The spider ignores movement restrictions caused by webs, and the spider knows the location of any other creature in contact with the same web.\n\n### Actions\n\nBite. Melee Attack Roll: +4, reach 5 ft. Hit: 1 Piercing damage plus 2 (1d4) Poison damage."
 },
 "Swarm of Bats": {
  "unlock": 8,
  "speed": "5 ft., Fly 30 ft.",
  "ac": 12,
  "scores": [
   5,
   15,
   10,
   2,
   12,
   4
  ],
  "saves": [
   -3,
   2,
   0,
   -4,
   1,
   -3
  ],
  "skills": {
   "Initiative": 2
  },
  "text": "Large Swarm of Tiny Beasts, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 11 (2d10)\nSpeed 5 ft., Fly 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 5 | -3 | -3 |\n| Dex | 15 | +2 | +2 |\n| Con | 10 | +0 | +0 |\n| Int | 2 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 4 | -3 | -3 |\n\nResistances Bludgeoning, Piercing, Slashing\nImmunities Charmed, Frightened, Grappled, Paralyzed, Petrified, Prone, Restrained, Stunned\nSenses Blindsight 60 ft.; Passive Perception 11\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Traits\n\nSwarm. The swarm can occupy another creature’s space and vice versa, and the swarm can move through any opening large enough for a Tiny bat. The swarm can’t regain Hit Points or gain Temporary Hit Points.\n\n### Actions\n\nBites. Melee Attack Roll: +4, reach 5 ft. Hit: 5 (2d4) Piercing damage, or 2 (1d4) Piercing damage if the swarm is Bloodied."
 },
 "Swarm of Insects": {
  "unlock": 8,
  "speed": "20 ft., Climb or Fly 20 ft. (GM’s choice)",
  "ac": 11,
  "scores": [
   3,
   13,
   14,
   1,
   7,
   1
  ],
  "saves": [
   -4,
   1,
   2,
   -5,
   -2,
   -5
  ],
  "skills": {
   "Initiative": 1
  },
  "text": "Medium Swarm of Tiny Beasts, Unaligned\n\nAC 11 · Initiative +1 (11)\nHP 19 (3d8 + 6)\nSpeed 20 ft., Climb or Fly 20 ft. (GM’s choice)\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 3 | -4 | -4 |\n| Dex | 13 | +1 | +1 |\n| Con | 14 | +2 | +2 |\n| Int | 1 | -5 | -5 |\n| Wis | 7 | -2 | -2 |\n| Cha | 1 | -5 | -5 |\n\nResistances Bludgeoning, Piercing, Slashing\nImmunities Charmed, Frightened, Grappled, Paralyzed, Petrified, Prone, Restrained, Stunned\nSenses Blindsight 30 ft.; Passive Perception 8\nLanguages None\nCR ½ (XP 100; PB +2)\n\n### Traits\n\nSpider Climb. If the swarm has a Climb Speed, the swarm can climb difficult surfaces, including along ceilings, without needing to make an ability check.\n\nSwarm. The swarm can occupy another creature’s space and vice versa, and the swarm can move through any opening large enough for a Tiny insect. The swarm can’t regain Hit Points or gain Temporary Hit Points.\n\n### Actions\n\nBites. Melee Attack Roll: +3, reach 5 ft. Hit: 6 (2d4 + 1) Poison damage, or 3 (1d4 + 1) Poison damage if the swarm is Bloodied."
 },
 "Swarm of Piranhas": {
  "unlock": 8,
  "speed": "5 ft., Swim 40 ft.",
  "ac": 13,
  "scores": [
   13,
   16,
   9,
   1,
   7,
   2
  ],
  "saves": [
   1,
   3,
   -1,
   -5,
   -2,
   -4
  ],
  "skills": {
   "Initiative": 3
  },
  "text": "Medium Swarm of Tiny Beasts, Unaligned\n\nAC 13 · Initiative +3 (13)\nHP 28 (8d8 - 8)\nSpeed 5 ft., Swim 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 13 | +1 | +1 |\n| Dex | 16 | +3 | +3 |\n| Con | 9 | -1 | -1 |\n| Int | 1 | -5 | -5 |\n| Wis | 7 | -2 | -2 |\n| Cha | 2 | -4 | -4 |\n\nResistances Bludgeoning, Piercing, Slashing\nImmunities Charmed, Frightened, Grappled, Paralyzed, Petrified, Prone, Restrained, Stunned\nSenses Darkvision 60 ft.; Passive Perception 8\nLanguages None\nCR 1 (XP 200; PB +2)\n\n### Traits\n\nSwarm. The swarm can occupy another creature’s space and vice versa, and the swarm can move through any opening large enough for a Tiny piranha. The swarm can’t regain Hit Points or gain Temporary Hit Points.\n\nWater Breathing. The swarm can breathe only underwater.\n\n### Actions\n\nBites. Melee Attack Roll: +5 (with Advantage if the target doesn’t have all its Hit Points), reach 5 ft. Hit: 8 (2d4 + 3) Piercing damage, or 5 (1d4 + 3) Piercing damage if the swarm is Bloodied."
 },
 "Swarm of Rats": {
  "unlock": 2,
  "speed": "30 ft., Climb 30 ft.",
  "ac": 10,
  "scores": [
   9,
   11,
   9,
   2,
   10,
   3
  ],
  "saves": [
   -1,
   2,
   -1,
   -4,
   0,
   -4
  ],
  "skills": {
   "Initiative": 0
  },
  "text": "Medium Swarm of Tiny Beasts, Unaligned\n\nAC 10 · Initiative +0 (10)\nHP 14 (4d8 - 4)\nSpeed 30 ft., Climb 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 9 | -1 | -1 |\n| Dex | 11 | +0 | +2 |\n| Con | 9 | -1 | -1 |\n| Int | 2 | -4 | -4 |\n| Wis | 10 | +0 | +0 |\n| Cha | 3 | -4 | -4 |\n\nResistances Bludgeoning, Piercing, Slashing\nImmunities Charmed, Frightened, Grappled, Paralyzed, Petrified, Prone, Restrained, Stunned\nSenses Darkvision 30 ft.; Passive Perception 10\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Traits\n\nSwarm. The swarm can occupy another creature’s space and vice versa, and the swarm can move through any opening large enough for a Tiny rat. The swarm can’t regain Hit Points or gain Temporary Hit Points.\n\n### Actions\n\nBites. Melee Attack Roll: +2, reach 5 ft. Hit: 5 (2d4) Piercing damage, or 2 (1d4) Piercing damage if the swarm is Bloodied."
 },
 "Swarm of Ravens": {
  "unlock": 8,
  "speed": "10 ft., Fly 50 ft.",
  "ac": 12,
  "scores": [
   6,
   14,
   12,
   5,
   12,
   6
  ],
  "saves": [
   -2,
   2,
   1,
   -3,
   1,
   -2
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 5
  },
  "text": "Medium Swarm of Tiny Beasts, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 11 (2d8 + 2)\nSpeed 10 ft., Fly 50 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 6 | -2 | -2 |\n| Dex | 14 | +2 | +2 |\n| Con | 12 | +1 | +1 |\n| Int | 5 | -3 | -3 |\n| Wis | 12 | +1 | +1 |\n| Cha | 6 | -2 | -2 |\n\nSkills Perception +5\nResistances Bludgeoning, Piercing, Slashing\nImmunities Charmed, Frightened, Grappled, Paralyzed, Petrified, Prone, Restrained, Stunned\nSenses Passive Perception 15\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Traits\n\nSwarm. The swarm can occupy another creature’s space and vice versa, and the swarm can move through any opening large enough for a Tiny raven. The swarm can’t regain Hit Points or gain Temporary Hit Points.\n\n### Actions\n\nBeaks. Melee Attack Roll: +4, reach 5 ft. Hit: 5 (1d6 + 2) Piercing damage, or 2 (1d4) Piercing damage if the swarm is Bloodied.\n\nCacophony (Recharge 6). Wisdom Saving Throw: DC 10, one creature in the swarm’s space. Failure: The target has the Deafened condition until the start of the swarm’s next turn. While Deafened, the target also has Disadvantage on ability checks and attack rolls."
 },
 "Tiger": {
  "unlock": 8,
  "speed": "40 ft.",
  "ac": 13,
  "scores": [
   17,
   16,
   14,
   3,
   12,
   8
  ],
  "saves": [
   3,
   3,
   2,
   -4,
   1,
   -1
  ],
  "skills": {
   "Initiative": 3,
   "Perception": 3,
   "Stealth": 7
  },
  "text": "Large Beast, Unaligned\n\nAC 13 · Initiative +3 (13)\nHP 30 (4d10 + 8)\nSpeed 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 17 | +3 | +3 |\n| Dex | 16 | +3 | +3 |\n| Con | 14 | +2 | +2 |\n| Int | 3 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 8 | -1 | -1 |\n\nSkills Perception +3, Stealth +7\nSenses Darkvision 60 ft.; Passive Perception 13\nLanguages None\nCR 1 (XP 200; PB +2)\n\n### Actions\n\nRend. Melee Attack Roll: +5, reach 5 ft. Hit: 10 (2d6 + 3) Slashing damage. If the target is a Large or smaller creature, it has the Prone condition.\n\n### Bonus Actions\n\nNimble Escape. The tiger takes the Disengage or Hide action."
 },
 "Venomous Snake": {
  "unlock": 2,
  "speed": "30 ft., Swim 30 ft.",
  "ac": 12,
  "scores": [
   2,
   15,
   11,
   1,
   10,
   3
  ],
  "saves": [
   -4,
   2,
   0,
   -5,
   0,
   -4
  ],
  "skills": {
   "Initiative": 2
  },
  "text": "Tiny Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 5 (2d4)\nSpeed 30 ft., Swim 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 2 | -4 | -4 |\n| Dex | 15 | +2 | +2 |\n| Con | 11 | +0 | +0 |\n| Int | 1 | -5 | -5 |\n| Wis | 10 | +0 | +0 |\n| Cha | 3 | -4 | -4 |\n\nSenses Blindsight 10 ft.; Passive Perception 10\nLanguages None\nCR ⅛ (XP 25; PB +2)\n\n### Actions\n\nBite. Melee Attack Roll: +4, reach 5 ft. Hit: 4 (1d4 + 2) Piercing damage plus 3 (1d6) Poison damage."
 },
 "Vulture": {
  "unlock": 8,
  "speed": "10 ft., Fly 50 ft.",
  "ac": 10,
  "scores": [
   7,
   10,
   13,
   2,
   12,
   4
  ],
  "saves": [
   -2,
   0,
   1,
   -4,
   1,
   -3
  ],
  "skills": {
   "Initiative": 0,
   "Perception": 3
  },
  "text": "Medium Beast, Unaligned\n\nAC 10 · Initiative +0 (10)\nHP 5 (1d8 + 1)\nSpeed 10 ft., Fly 50 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 7 | -2 | -2 |\n| Dex | 10 | +0 | +0 |\n| Con | 13 | +1 | +1 |\n| Int | 2 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 4 | -3 | -3 |\n\nSkills Perception +3\nSenses Passive Perception 13\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Traits\n\nPack Tactics. The vulture has Advantage on an attack roll against a creature if at least one of the vulture’s allies is within 5 feet of the creature and the ally doesn’t have the Incapacitated condition.\n\n### Actions\n\nBeak. Melee Attack Roll: +2, reach 5 ft. Hit: 2 (1d4) Piercing damage."
 },
 "Warhorse": {
  "unlock": 4,
  "speed": "60 ft.",
  "ac": 11,
  "scores": [
   18,
   12,
   13,
   2,
   12,
   7
  ],
  "saves": [
   4,
   1,
   1,
   -4,
   3,
   -2
  ],
  "skills": {
   "Initiative": 1
  },
  "text": "Large Beast, Unaligned\n\nAC 11 · Initiative +1 (11)\nHP 19 (3d10 + 3)\nSpeed 60 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 18 | +4 | +4 |\n| Dex | 12 | +1 | +1 |\n| Con | 13 | +1 | +1 |\n| Int | 2 | -4 | -4 |\n| Wis | 12 | +1 | +3 |\n| Cha | 7 | -2 | -2 |\n\nSenses Passive Perception 11\nLanguages None\nCR ½ (XP 100; PB +2)\n\n### Actions\n\nHooves. Melee Attack Roll: +6, reach 5 ft. Hit: 9 (2d4 + 4) Bludgeoning damage. If the target is a Large or smaller creature and the horse moved 20+ feet straight toward it immediately before the hit, the target takes an extra 5 (2d4) Bludgeoning damage and has the Prone condition."
 },
 "Weasel": {
  "unlock": 2,
  "speed": "30 ft., Climb 30 ft.",
  "ac": 13,
  "scores": [
   3,
   16,
   8,
   2,
   12,
   3
  ],
  "saves": [
   -4,
   3,
   -1,
   -4,
   1,
   -4
  ],
  "skills": {
   "Initiative": 3,
   "Acrobatics": 5,
   "Perception": 3,
   "Stealth": 5
  },
  "text": "Tiny Beast, Unaligned\n\nAC 13 · Initiative +3 (13)\nHP 1 (1d4 - 1)\nSpeed 30 ft., Climb 30 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 3 | -4 | -4 |\n| Dex | 16 | +3 | +3 |\n| Con | 8 | -1 | -1 |\n| Int | 2 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 3 | -4 | -4 |\n\nSkills Acrobatics +5, Perception +3, Stealth +5\nSenses Darkvision 60 ft.; Passive Perception 13\nLanguages None\nCR 0 (XP 10; PB +2)\n\n### Actions\n\nBite. Melee Attack Roll: +5, reach 5 ft. Hit: 1 Piercing damage."
 },
 "Wolf": {
  "unlock": 2,
  "speed": "40 ft.",
  "ac": 12,
  "scores": [
   14,
   15,
   12,
   3,
   12,
   6
  ],
  "saves": [
   2,
   2,
   1,
   -4,
   1,
   -2
  ],
  "skills": {
   "Initiative": 2,
   "Perception": 5,
   "Stealth": 4
  },
  "text": "Medium Beast, Unaligned\n\nAC 12 · Initiative +2 (12)\nHP 11 (2d8 + 2)\nSpeed 40 ft.\n\n| Ability | Score | Mod | Save |\n| :--- | :---: | :---: | :---: |\n| Str | 14 | +2 | +2 |\n| Dex | 15 | +2 | +2 |\n| Con | 12 | +1 | +1 |\n| Int | 3 | -4 | -4 |\n| Wis | 12 | +1 | +1 |\n| Cha | 6 | -2 | -2 |\n\nSkills Perception +5, Stealth +4\nSenses Darkvision 60 ft.; Passive Perception 15\nLanguages None\nCR ¼ (XP 50; PB +2)\n\n### Traits\n\nPack Tactics. The wolf has Advantage on attack rolls against a creature if at least one of the wolf’s allies is within 5 feet of the creature and the ally doesn’t have the Incapacitated condition.\n\n### Actions\n\nBite. Melee Attack Roll: +4, reach 5 ft. Hit: 5 (1d6 + 2) Piercing damage. If the target is a Medium or smaller creature, it has the Prone condition."
 }
}
