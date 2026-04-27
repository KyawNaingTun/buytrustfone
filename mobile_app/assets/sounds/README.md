# Chat Sound Assets

Drop two short audio files in this directory:

- `message_sent.mp3` — plays after a message is successfully sent (subtle, ~200ms).
- `message_received.mp3` — plays when a message arrives in a conversation the user is not currently viewing (subtle, ~300ms).

Until these files are added, the chat-sound feature is silent — `ChatSoundService` catches asset-missing errors and ignores them.

Suggested sources: freesound.org, notificationsounds.com, or any short royalty-free UI chime.
