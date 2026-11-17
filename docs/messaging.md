# Messaging and encryption

The messaging system covers DMs, small group chats, department and cell chats,
and large channels for a church or a whole level. **Encryption depends on group
size.** Small groups get full end-to-end encryption, where it is practical.
Large channels are protected by RLS only, because re-keying hundreds of members
on low-end phones over 3G costs too much.

## Chat types

| Type | Members | Encryption | Who posts | Lives in |
| --- | --- | --- | --- | --- |
| Direct message | Two verified members (same church or same domain) | Full E2E | Both | Chat tab |
| Cell / zone chat | One cell or zone (typically 5 to 50) | Full E2E, re-keyed when members change | All members | Chat tab |
| Department / group chat | One department or group | Full E2E, re-keyed when members change | All members | Chat tab |
| Church channel | All verified members of a church (can be hundreds) | RLS only | Admin only (broadcast) | Chat tab |
| Level channel | All verified members of a level (can be thousands) | RLS only | Admin only | Chat tab |
| Forum thread | Forum members | RLS only, asynchronous | Any member | Community tab |

"RLS only" means Postgres row-level security limits reads to members of that
church or level. Supabase infrastructure can read the messages, but no one
outside the group can.

**E2E limit of about 200 members.** Groups above this size use RLS only.

## Encryption design

### RSA-2048 key pair per user

- Generated on the device with `pointycastle`.
- The **private key never leaves the device**. It is stored in iOS Keychain or Android Keystore through `flutter_secure_storage`.
- The public key is stored in `profiles.rsa_public_key`. It is public by design.
- It is used **only** to encrypt and decrypt conversation session keys, never message content, because RSA is too slow for that.
- Upgrading to 3072-bit is planned for Step 4.

### AES-256-GCM session key per conversation

- Generated with the `cryptography` package when a conversation is created.
- For each participant, the key is encrypted with that participant's RSA public key and stored in `conversation_keys`.
- GCM's 128-bit authentication tag detects tampering or corruption.

### Secure storage

- The RSA private key and the decrypted session keys cached for the current session live in hardware-backed secure storage.
- The cache is cleared on logout or after a configurable idle period.
- Supabase never stores or transmits a private key or a decrypted session key.

### Sending

1. Load the session key from the secure-storage cache. If it is missing, fetch our own encrypted copy from `conversation_keys` and decrypt it with our RSA private key.
2. Encrypt the plaintext with a random 96-bit nonce using AES-256-GCM, producing ciphertext and a 128-bit tag.
3. Store only `ciphertext`, `nonce`, `auth_tag`, `sender_id`, `conversation_id` and the timestamp.
4. Supabase Realtime pushes the new row to subscribed recipients.

### Receiving

1. A Realtime event delivers the ciphertext and nonce. A separate push says only "New message from [Name]" (Kiswahili: "Ujumbe mpya kutoka [Jina]"). **Content is never in a push.**
2. Get the session key from the cache, or decrypt it from `conversation_keys`.
3. Decrypt it. If the tag check fails, the message shows as "[Message could not be verified]".
4. Store the plaintext in a local encrypted Hive or SQLite store for offline reading and search.

### Media in E2E chats

Voice notes, images and files are encrypted with the conversation key before
upload, and the encrypted blob is stored. Storage RLS ensures only conversation
members can even request the download URL. Recipients decrypt locally.

## Re-keying

Re-keying applies only to E2E groups.

- **Member added:** a new session key is generated, encrypted for every current member including the new one, and distributed. The new member cannot read older messages.
- **Member removed:** a new key goes to the remaining members. The removed member cannot read future messages.
- Re-keying runs in the background. Messages keep flowing while it happens.
- Each message records the `key_version` it was encrypted with.

## Key management

| Situation | Handling |
| --- | --- |
| **Opt-in key backup** | The member sets a recovery passphrase of at least 12 characters. The private key is AES-256 encrypted with it and the blob is stored in Supabase. On a new device, entering the passphrase restores the key. ChurchFleva never knows the passphrase. A forgotten passphrase cannot be recovered. |
| **Key lost without backup** | A new key pair is generated and its public key replaces the old one. New session keys are generated for every E2E conversation. Old messages show "[Message history unavailable — key was reset]". Old ciphertext is **kept** because others still hold keys. Group members see "[Name] has a new device — message history before [date] is not accessible to them". |
| **Key missing** (`rsa_public_key IS NULL`) | E2E conversations are locked with a banner: "Your secure chat key is missing. Tap to regenerate." Tapping generates the key pair on the device, stores the private key, writes the public key, and re-encrypts `conversation_keys` for active conversations. |

## Search

The server stores only ciphertext, so **E2E messages can only be searched on the
device**. Search uses a local encrypted SQLite/Hive (`drift`/`sqflite`) index of
decrypted messages. After a fresh install, the index is rebuilt from server
history if the key is still valid. Search covers only messages received on the
current device. RLS-only channels can be searched on the server.

## Features

- Message types: text and emoji, voice notes, images (compressed before upload), files (PDFs and documents, up to 25 MB), scripture cards that open the reference.
- Reply with a quoted preview. Forward to another conversation.
- Emoji reactions. These are metadata and are **not encrypted**.
- Read receipts: ✓ sent, ✓✓ delivered, blue ✓✓ read.
- Typing indicator through Realtime presence. It is never stored.
- Mute (no pushes) and archive (hidden from the list, reachable from Archive).
- A DM can be started by either party, and both must be verified.
- Group chats are created by a church admin or cell leader. Members are added automatically from cell, department or group membership. The group admin sets the name and avatar.
- A church admin can remove members from a group chat.
- A sender can delete their own message. The ciphertext is deleted from Supabase and removed from every recipient's local store.
- Chat stays locked for unverified members.

## Schema

```sql
conversations (id, type ['dm'|'cell'|'dept'|'group'|'church'|'level'],
               unit_id uuid,            -- the cell / dept / group / church
               is_e2e boolean,          -- true for dm/cell/dept/group
               name text, avatar_url text, created_at)

conversation_members (...)

conversation_keys (conversation_id, member_id,
                   encrypted_key text,  -- AES key encrypted with the member's RSA public key
                   key_version int,     -- increments on each re-key
                   created_at)

messages (id, conversation_id, sender_id,
          ciphertext text, nonce text, auth_tag text,
          message_type ['text'|'voice'|'image'|'file'|'scripture'],
          reply_to_id uuid, key_version int, sent_at, deleted_at)

message_reactions (...)
message_read_receipts (...)
-- RLS: a member can only read messages in conversations they belong to.
```
