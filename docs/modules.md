# Adventure modules, format 1

Open **Adventures → Open module folder**. Save an ordinary UTF-8 JSON file there, then select **Reload modules**. Files are limited to 1 MiB. Use a unique ID. An active save keeps its copy of the module, so use a new ID for a playtest revision. No executable scripts, remote assets or model prompts are needed.

This example can be saved as **lantern.json**.

```json
{
  "format": 1,
  "id": "lost-lantern-v1",
  "title": "The Lost Lantern",
  "objective": "Find the signal lamp.",
  "start": "jetty",
  "rooms": {
    "jetty": {
      "name": "Jetty",
      "text": "A mooring rope disappears under the boards.",
      "actions": [
        {
          "label": "Follow the rope",
          "check": "Investigation", "dc": 12,
          "unless": ["searched"], "always": ["searched"],
          "text": "The lamp is tangled in a net.", "give": ["lamp"],
          "fail": "The tide hides the other end."
        },
        {
          "label": "Ask the ferryman for help",
          "unless": ["lamp"], "give": ["lamp"],
          "text": "He hauls in the net. A lamp rolls out."
        },
        {
          "label": "Light the signal", "need": ["lamp"],
          "text": "The ferry turns for shore.", "xp": 100, "finish": true
        }
      ]
    }
  }
}
```

## Actions and encounters

Each room has a name, description in **text** and an **actions** array. Give each action a **label**. Optional properties control its outcome.

| Field | Behavior |
| --- | --- |
| need, unless | Require every named flag or hide the choice when any excluded flag is present. |
| give, take, always | Arrays of module-local flag names. Give or take on success. Always adds flags even on a failed skill check. |
| check, dc | Use an English skill name from Training and a difficulty from 1 to 40. The acting hero rolls. |
| text, fail | Journal entry for success or failure. |
| to | Move to another room ID on success. |
| battle | Start a fight. A victory applies the success branch. Retreat or defeat leaves the party in the room. Use a separate choice for a skill check. |
| xp | Award this many XP to each participating hero once per room and action index. |
| finish | Set to true to end the adventure on success. |

A battle needs a map index. Use 0 for the patrol, 1 for the flooded crossing or 2 for the relay keeper. By default the encounter scales to the party. Override **count** (1–14), **name**, **hp**, **ac**, **hit**, **die** or **bonus** for the group. Maps define terrain, attack patterns and enemy roles. An example follows.

```json
{"label":"Face the sentry","battle":{"map":0,"count":1,"name":"Sentry","hp":12,"ac":13,"hit":3,"die":6,"bonus":1},"xp":100,"to":"jetty"}
```

Give every failed check a way forward. The loader checks references and field types. Authors are responsible for reachability and encounter balance. The bundled [observatory](../game/modules/observatory.json) and [mine](../game/modules/drift.json) illustrate both routes and combats.
