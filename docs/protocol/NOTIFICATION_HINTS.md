# Notification hints

larksd owns `org.freedesktop.Notifications` and advertises `actions`, `body`,
`icon-static` and `persistence`. A notification stays until the user dismisses
it, the app closes it, or it is evicted. Only `transient` notifications expire;
a positive `expire_timeout` sets how long the banner stays up.

## Standard hints Larks reads

`urgency`, `category`, `desktop-entry`, `image-data`, `image-path`,
`resident`, `transient`, `suppress-sound`, `sound-name`, `sound-file`,
`action-icons`, `value` (progress), `x`, `y`.

Set `desktop-entry`. A tap runs the `default` action when there is one, and
otherwise focuses or starts the app the entry names.

## Larks hints

Other servers ignore them, so apps can send them everywhere.

| Hint | Type | Meaning |
|---|---|---|
| `x-larks-alert` | `b` | Whether this post shows a banner and wakes the screen. Without it, a new notification alerts and a replacement alerts only when its summary, body or image changed. |
| `x-larks-group` | `s` | Notifications of one app with the same value belong together. Without it, the app is the group. |
| `x-larks-group-summary` | `b` | This notification stands for its group instead of being one of its members. |
| `x-larks-time` | `x` | When it happened, in milliseconds since the epoch. Without it, arrival time. |
| `x-larks-messages` | `a(ss)` | The latest messages of a conversation as (sender, text), oldest first. Larks keeps the last 5. |
| `x-larks-clearable` | `b` | False: the user can't dismiss it and actions don't close it; it stays until the app closes it. Default true. |

Groups never cross apps: larksd scopes the group to `desktop-entry`, else
the app name, else the D-Bus sender.

## Calls

A call ringing here is category `call.incoming` with urgency critical: its
banner stays until the notification closes, and shows its actions without
being expanded. Post it with `x-larks-clearable` false, and replace it with
a quiet `resident` one of category `call` while the call goes on.

On a phone, while the session is locked and a `call.incoming` or `call`
notification stands whose `desktop-entry` is the calls app the settings name
(`lockScreen.callsApp`, by default `org.larks.Calls`), Larks shows that
app's window over the lock screen. The window keeps running, takes touch,
and the screen wakes when it first shows; the keyboard stays with the lock
screen. The app has to be running: whoever posts the call starts it. On
Larks phones larks-apps' `calls-manager` posts both notifications and
starts the calls app when a call rings while the phone is locked.

## Messaging apps

- One notification per conversation, `replaces_id` on every new message.
- `x-larks-group` = the conversation, `x-larks-messages` = its last messages.
- Read receipts and edits that need no attention: `x-larks-alert` false.
- Close it with `CloseNotification` once the conversation is read.

LarksDroid maps Android notifications onto the same hints: the Android group
key, the group summary flag, `when`, MessagingStyle messages, and Android's own
heads-up decision as `x-larks-alert`, and `isClearable()` as
`x-larks-clearable`.
