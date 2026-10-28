# Training encounter and rules evidence

28 October 2026. This increment implements a bounded combat procedure, not a complete character or spell engine.

## Sources checked

Read the local 2024 Player's Handbook at `D:/library-pdf/D&D 5e - Players Handbook 2024.pdf`, printed pages 12 (attack rolls, natural 1/20), 15 (reactions), 23 (initiative), 25-26 (attack procedure/reach), 27-28 (damage and critical hits), 29 (knockout), and 316 (Shield). This PDF's zero-based page index is printed page minus two. Text was extracted locally; rendered pages 29 and 316 were also visually inspected. No book text or page images were added to the repository.

Cross-checked against official [Playing the Game](https://www.dndbeyond.com/sources/dnd/br-2024/playing-the-game), [Shield](https://www.dndbeyond.com/spells/2619019-shield) and [Player's Handbook errata](https://www.dndbeyond.com/sources/dnd/sae/players-handbook), accessed 28 October 2026. The checked errata has no replacement Shield spell entry; its armor-shield correction concerns equipment, not this spell.

| Supported procedure | Implementation and evidence |
| --- | --- |
| Initiative | One d20 + the fixture Dexterity modifier per participant; descending totals. PC ties use the player's submitted order. Sentinel ties go last by authored DM policy. Initiative rolls and final order persist. |
| Turn order | One melee attack or pass ends a PC turn. Each turn has a monotonic ID plus round count. Sentinel actions run through the same core attack procedure. Unconscious actors still reach their turn start for effect expiration, then skip action choice. |
| Attack roll | Total meeting AC hits. Natural 1 misses; natural 20 hits and is critical. No critical success is added to ordinary search checks. |
| Damage | One configured weapon die plus configured modifier; critical hits roll two dice and add the modifier once. There are no extra damage dice, resistances, temporary HP or damage-type interactions in this fixture. |
| Shield trigger | A hit against the conscious prepared caster with an available reaction and level-1 slot creates a persisted decision. The attack die, bonus, target and turn are frozen; no damage dice have been rolled or HP changed. |
| Shield resolution | Cast spends one slot and the reaction, adds 5 AC and rechecks the same attack, including its natural-20 status. Decline spends neither resource. A hit still reaching the new AC deals damage. The spell needs no concentration. |
| Shield duration | Protection ends at the start of that caster's next turn, including a skipped unconscious turn. Reaction availability refreshes then; spell slots do not. Becoming unconscious alone does not end the spell. The ended encounter is retained as a final combat snapshot; a general exploration clock and effects outside initiative are not implemented. |
| Knockout | All attacks in this authored training encounter opt for melee knockout: damage that would reduce HP to zero leaves 1 HP and unconsciousness. No death save is required. Sentinel stops targeting unconscious PCs. |
| Recovery | After combat, explicit `wait` advances one quiet hour, ending the party's knockout unconsciousness without healing or slot restoration. It represents passage of time, not a voluntary action by an unconscious PC. No Hit Dice are spent. Only knockout recovery is supported; this is not a general Short Rest command. |

## Authored scenario constraints

The sentinel is an original training construct, not a copied monster block. Its behavior targets the first conscious PC in the displayed roster. Players choose when to start training, choose each PC action and decide whether to cast Shield. All combat rolls and HP in this encounter are intentionally visible to the player; no hidden attacker or spell information is passed through the prompt.

The party's fixture combat profiles are original prepared test statistics, not legal level/class builds. Mara is assumed to have Shield prepared, one available level-1 slot, the ability to speak, and a free hand for somatic components. Her slot is only usable for Shield in this slice. The other profiles have no supported spells. This does not establish character creation, preparation or general component checking.

Five distinct five-foot squares form a fixed cross: sentinel at the center, four PCs on cardinal neighbors. All supported attacks have five-foot reach, clear sight, no intervening cover and no advantage/disadvantage. The core checks reach against that geometry. Movement, opportunity attacks, bonus actions, reactions other than Shield, allies as targets, ranged attacks and general conditions are unsupported and have no enabled commands.

The sentinel does not block the observatory objective. Training can be attempted once per save. `yield` ends training on a PC turn with HP and spent slots retained. During a pending hit, the player must first cast or decline; yielding cannot erase that attack. Victory and defeat are persisted outcomes. After defeat, waiting wakes the party and the original noncombat route remains available. This training policy does not settle campaign death/reload or general encounter difficulty.

## Transaction and save compatibility

The pending decision and all combat resources live inside the campaign snapshot. Receipt, snapshot, RNG, journal and mechanical events share one SQLite transaction. A failed ledger insert rolls them all back. An exact committed retry returns its receipt; a different request against the old revision fails. The decision ID is tied to the sentinel's turn and must match the reacting actor.

Schema 1 gains optional `combat` and default-zero `waited_seconds` fields. Foundation saves and receipts remain readable without an open-time rewrite. The original observatory content ID remains unchanged; the additive encounter has its own pinned `training-sentinel-v1` ID. Newer combat saves require this core version: the previous binary rejects unknown fields and must not be used as a downgrade path. Future format changes still require explicit compatibility/migration work.

The full Stage 1 milestone remains partial: this proves a short encounter and persistent interrupt, but prepared legal character sheets, reusable tactical layouts, broader procedures and source-by-source conformance remain outstanding. Local DM and installed WinUI delivery follow separately.
