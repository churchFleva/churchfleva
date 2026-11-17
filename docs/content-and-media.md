# Content and media

## Block editor

Sermons, news articles and the Word of the Day all use one structured block
editor. Content is stored as a JSONB array of typed blocks in `body_json`, which
has a GIN index for search.

```json
[
  { "id": "uuid",          // stable, used for delta sync
    "type": "paragraph",
    "order": 1,            // re-orderable integer for drag and drop
    "data": { } }          // type-specific payload
]
```

| Type | Data fields |
| --- | --- |
| `paragraph` | `text`, `align` |
| `heading` | `text`, `level` (1, 2 or 3) |
| `quote` | `text`, `attribution` |
| `image` | `url`, `blurhash`, `width`, `height`, `caption`, `alt` |
| `gallery` | array of image objects (news) |
| `video` | `url`, `duration_secs`, `caption`, `thumbnail{}` |
| `audio` | `url`, `duration_secs`, `title` |
| `youtube` | `video_id`, `start_secs`, `caption` |
| `pdf` | `url`, `filename`, `size_bytes`, `page_count` |
| `bible_verse` | `reference`, `text`, `translation` (NIV, KJV or Sw) |
| `scripture_card` | `reference`, `text`, `background_color` |
| `list` | `style` (bullet or numbered), `items[]` |
| `callout` | `text`, `color` (info, warning, success or neutral) |
| `divider` | `{}` |

Planning v6 says "13 block types" but lists 14 when you include `gallery`. The
news section names `gallery` as a block type.

## Media as JSONB

All media is stored as **one JSONB column**, never as separate `_url`,
`_blurhash`, `_width` and `_height` columns. New metadata can be added without a
migration.

```text
image:   { url, blurhash, width, height, size_bytes }
video:   { url, duration_secs, size_bytes, thumbnail: { url, blurhash, width, height } }
audio:   { url, duration_secs, size_bytes }
pdf:     { url, filename, size_bytes, page_count }
gallery: [ { url, blurhash, width, height }, ... ]
social_posts.media: [ { type: "image", ... }, { type: "video", ..., thumbnail: {...} } ]
```

Flutter renders the blurhash as a coloured placeholder (`flutter_blurhash`) while
the real media loads. On 3G this matters a lot. The model classes parse these
objects, for example `MediaImage.fromJson(sermon.thumbnail)`.

### Upload pipeline

1. Flutter uploads to Supabase Storage with `supabase_flutter` and gets the storage path and CDN URL.
2. The Edge Function **`process_media_upload`** reads the file and computes dimensions, blurhash (images and video thumbnails), duration (audio and video), page count (PDF) and size. It builds the `json_object`.
3. It inserts a row into **`media_files`** with that `json_object`. The entity type and ID are filled in when the content is saved.
4. On save, Flutter writes the `json_object` straight into the entity column (`sermons.thumbnail`, `news_articles.cover_image` and so on), with no second round-trip.

`media_files` is the central registry. It is used to find orphaned files,
audit storage per unit, and regenerate blurhashes if the algorithm changes.

SDLC v3 adds these media optimisations:

- Avatars and banners resized to WebP on upload (200×200 and 800×300).
- Sermon audio at an adaptive bitrate: 64 kbps by default, 128 kbps on WiFi.
- Sermon video streamed as HLS chunks, never fully downloaded before playback.
- Progressive download that caches the first minute.
- Storage served through a CDN edge close to Africa.

## Publishing and approval

Content starts at a level the author is allowed to use.

1. The author creates a sermon, news item or event at their level (for example the local church).
2. They choose the broadcast level. **Their own level publishes immediately.** A higher level (province, national) sends an approval request to that level's authorised leader.
3. The approver previews it and either approves it, which publishes it immediately, or rejects it with feedback for the author.
4. **Any edit** to approved content aimed at a higher level goes through approval again. Edits to own-level content do not.

News status lifecycle: `draft → pending_approval → published | rejected`. A
rejection carries a `rejection_note`. Editing after a rejection resets the
status to `draft`.

**Scheduled publishing:** content with a future `scheduled_at` is published by a
`pg_cron` job (or an Edge Function cron), which sets `published_at`. WODs
scheduled ahead are published at midnight on their date.

## Sermons

- Single sermons and series (`sermon_series`, `sermons`, `sermon_episodes`).
- Audio, video, PDF attachments, live recording, YouTube links.
- Completion tracking (`sermon_completions`) with reminders.
- Offline: the automatic cache plus an explicit download manager (Step 3) with progress bar, app-local storage and a delete button. Downloaded sermons get their own "Downloaded" section.
- Sermon screen actions: Download, Clip (Step 4), Share.
- **Clips (Step 4):** members and leaders pick a 1 to 3 minute segment (`start_secs`, `end_secs`, `clip_url`), add a title and scripture caption, and share it as a feed post or a WhatsApp deep link with a public view link. Clip views and shares are counted separately from full plays (`sermon_clips`).
- Guests: finishing a sermon triggers the salvation prompt.

## News and articles

A full editorial system inside the church hierarchy.

- Block-editor body, a `cover_image` and a `gallery`.
- **Categories** are defined per unit by admins, with an English name, a Kiswahili name (`name_sw`), a colour and a sort order. Examples: Announcements, Testimonies, Events, Outreach. They appear as a coloured label on cards.
- **Tags** are free-form, shared per unit, and many-to-many. They appear as pills under the title.
- **Comments** come from verified members and allow **one level** of replies. `allow_comments` can switch them off for sensitive posts.
- Likes are limited to one per member. Views are recorded, and guest views have `profile_id = NULL`.
- `is_featured` pins an article to the top of the feed and the Home strip with a "Featured" label. Keep one per unit; this is enforced in the app.
- `allow_guest` overrides the unit's guest-news setting for a single article.

```sql
news_articles:
  status        TEXT CHECK (status IN ('draft','pending_approval','published','rejected'))
  body_json     JSONB        -- GIN indexed
  cover_image   JSONB        -- { url, blurhash, width, height }
  gallery       JSONB        -- [ {...}, ... ]
  allow_comments BOOLEAN DEFAULT true
  allow_guest    BOOLEAN DEFAULT false
  scheduled_at  TIMESTAMPTZ  -- NULL = publish as soon as approved
  published_at  TIMESTAMPTZ  -- set by the system
  is_featured   BOOLEAN

news_categories      (id, unit_id, name, name_sw, color_hex, sort_order)  UNIQUE(unit_id, name)
news_tags            (id, unit_id, name)                                  UNIQUE(unit_id, name)
news_article_tags    (article_id, tag_id)
news_comments        (id, article_id, author_id, body, reply_count)
news_comment_replies (id, comment_id, article_id, author_id, body)
news_likes           (article_id, profile_id)  PRIMARY KEY
news_views           (id, article_id, profile_id NULL for guests)
```

## Word of the Day

| Aspect | Rule |
| --- | --- |
| Publishers | Any content creator or admin at any level. Each level manages its own WOD calendar. |
| Uniqueness | `UNIQUE(unit_id, date)`, one per level per day. Publishing again replaces it. |
| Home display | Every ancestor level's WOD for today is **stacked**: National at the top, then Province, then Church at the bottom. Church is shown last and largest because it is the most personal. A level with no WOD today is silently left out, so there is never an empty card. |
| Query | A recursive CTE collects the member's ancestor `unit_id`s, then `SELECT * FROM word_of_day WHERE unit_id IN (...) AND date = today ORDER BY level_order`. |
| Engagement | Reactions 👍 ❤️ 🙏 🎉, one per member per WOD (`word_of_day_reactions`). Comments are open and admins can moderate them (`word_of_day_comments`). |
| Offline | Today's WOD is cached in Hive on first load. |
| Guests | Visible when `allow_guest = true`. |

## Other content modules

- **Announcements:** rich text, level-scoped, priority flag, comments and views, push plus SMS, scheduled sending. Home shows pinned and recent ones as a ribbon.
- **Events:** rich media posts, Google Maps location, RSVP (Going, Maybe, Not going), recurring events, reminders, comments, level-scoped broadcast. Check-in uses a GPS geofence, a QR scanner or manual counts by group (Men, Women, Youth, Children). Check-ins work offline and are queued.
- **Live streams:** `live_streams` with comments and viewer tracking. Reached from the drawer.
- **Library:** eBooks, audio, video and YouTube playlists in categories, free or paid per item. Paid items use **manual M-PESA proof**: the member pays the church's number, uploads a screenshot, and the church billing admin confirms and unlocks the item (`library_payments`). Bought items appear in My Library.
- **Inherited content:** child churches can show parent content labelled "From [parent]". See [org-structure.md](org-structure.md#feature-2-parent-church).

## Language of content

The platform translates every UI string. **It never translates user-generated
content.** Sermons, news, events, WODs, chat, posts and library content appear
in whatever language the author wrote them.
