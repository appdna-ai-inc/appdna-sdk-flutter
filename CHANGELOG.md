## Unreleased

### Added

- `AppDNA.billing.restorePurchaseProductIds()` returns the restored **product ids** (`Future<List<String>>`), exactly as `restorePurchases()` does in the iOS, Android and React Native SDKs. Under `revenueCat` / `adapty` with a purchase controller these are the ids your controller's `AppDNARestoreOutcome.restored` returned. See [Billing](https://docs.appdna.ai/sdks/flutter/billing#restore-purchases).

### Fixed

- From the native SDKs: on iOS, a carousel page that shows only for a given earlier answer is drawn on an onboarding flow published before `settings.placement_rules: 4`, as on Android, instead of coming out blank.

- `AppDNA.billing.restorePurchases()` under `revenueCat` / `adapty` with a purchase controller came back empty while your provider had restored the purchase: it read only the store's entitlements. It still returns `Future<List<Entitlement>>`, and now includes an entitlement for every product the restore brought back (`status: 'active'`; the SDK does not know `expiresAt`, `isTrial` or `offerType` for a product your provider restored, so they are `null` / `false`).

### Fixed

- From the native SDKs: on Android, the last card of a `carousel_cards` paywall row rests where every other card rests (a `name_row` card at the leading edge), as on iOS. It could be left cut off at the trailing edge. No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).

### Fixed

- From the native SDKs: a bottom-sheet or centred-card paywall whose page background is set through `value` fills its sheet with that colour instead of a white band above the content; a gradient page uses its first stop. A background with `color` draws as before. No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall#bottom-sheet-and-centred-card).

### Added

- From the native SDKs: an onboarding measurement picker can draw feet and inches as two columns (`parts` on a unit), follow another answer on the step for its unit (`field_config.unit_source`), and hide the value above it (`show_value: false`); an `input_toggle` with `field_config.label_off` draws a two-sided switch. Unset keeps today's look. No API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).

### Fixed

- From the iOS SDK: a server-driven screen, an onboarding step with nested blocks, a survey or an in-app message opened from a Debug build on a real iPhone no longer risks crashing with "Thread stack size exceeded". Release builds were never affected. No API change.

### Fixed

- From the native SDKs: in dark appearance, a dark CTA or onboarding button on the system page that is turned into a light button gets a readable label when no label colour is set (it was drawn white). Light appearance is unchanged. No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).

## 1.0.34

### Added

- From the native SDKs: an onboarding flow or step takes `bottom_zone_edge`, a line, a soft shade and a fill at the top of the pinned button's area. Unset draws nothing. No API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs: `settings.progress_highlight_color` draws a lighter strip inside the fill of an onboarding flow's continuous progress bar. Unset draws the bar as before. No API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs: a paywall's close control and Back button take `inset_top`, `inset_side` and `tile_size` (under `dismiss` and `dismiss.back`). Unset keeps today's placement. No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).
- From the native SDKs: a paywall's `plans` section takes `selected_border_width` and `unselected_border_width`. Unset keeps 2 and 1. No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).
- From the native SDKs: a pointed paywall CTA button can have rounded corners (`cta_point_corner_radius`). Unset keeps them sharp. No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).
- From the native SDKs: a `speech_bubble` block takes `field_config.bubble_corner_radius`. Unset keeps 16. No API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs: an onboarding step takes `center_zone_fill`: its centre blocks are centred between the top blocks and the pinned button. Unset keeps them 32 under the top blocks. No API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs: `back_button_style.icon_stroke_width` and `icon_width` set the line thickness and the width of the onboarding back arrow or chevron. Unset keeps today's drawing. No API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs: a `speech_bubble` block takes `field_config.bubble_line_height`, `bubble_padding_vertical` and `bubble_padding_horizontal`. Unset keeps today's drawing. No API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs: a block's dashed border takes `block_style.border_dash_length` and `border_dash_gap`. Unset keeps 8 and 4. No API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs: an onboarding background picture takes `background.image_pin_top`: it stays at the top at the screen's width, the background's `color` under it. Unset keeps filling the screen. No API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs: an onboarding flow takes `progress_inset_left` and `progress_inset_right`, the progress bar's distance from the screen's edges. Unset keeps its usual place. No API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding#the-top-bar).
- From the native SDKs this release wraps: a paywall top-row title (`dismiss.nav_title`), price-first `grouped_list` rows with a check-only mark, the `app_rating` star colour and caption below the stars, a testimonial with the avatar beside the quote, and a survey question image as a small round avatar (`image_style: avatar`). No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall#top-row-title-price-first-rows-rating-colour-and-leading-avatar-testimonial).
- From the native SDKs this release wraps: a paywall `plans` section collapsed to one plan under a "show other plans" link (`more_plans_label`). No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall#one-plan-first-with-a-show-other-plans-link).
- From the native SDKs: an `agreement` block's checkbox size is authorable (`field_config.checkbox_size`, 16-40, unset 22).
- From the native SDKs: paywall plan names per selection state (`selected_name_color`, `selected_name_font_size`,
  `unselected_name_color`, `unselected_name_font_size`) and review stars' `star_size` / `star_style` (`filled` /
  `outline`); a `social_proof` app rating's stars now take `star_color`. Unset draws today's paywall.

### Changed

- From the native SDKs, **visible change on published paywalls with a pale gradient page:** a gradient whose every stop is light is read as its darkest stop, so the text nobody coloured is dark on it instead of white on near-white. Darker gradients, image and video pages are unchanged. No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).
- **Visible change on published onboarding flows:** a headline slider (`slider_style: "headline"`) takes only its track's 4 points of height, 12 below the stop icons, as the console previews it; the row was 24 points (31 dp on Android) tall or more, so the blocks under it move up by about 20 to 25. The thumb is centred on its value at both ends of the track. The touch area stays at least 44 points (48 dp). Other slider styles are unchanged. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- **Visible change on published line charts:** a `chart` line with `smooth` on (the default) is one smooth curve through its points. It was drawn flat at every point, so a rising series looked like a staircase. The new curve never passes the values it runs between, and two points draw a straight line. Charts with `smooth: false` and bar charts are unchanged. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- **Visible change on published sign-in steps:** in a `social_login` block with `button_text_align: "leading"`, every button's icon sits in one column as wide as the widest icon, so the labels line up. Each label used to start right after its own icon, up to 11 points apart; a button without an icon keeps the column empty. Centred buttons and `provider_layout: "icon_row"` are unchanged. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- **Visible change on published paywalls:** a paywall with no `layout.padding` draws its page padding at **24** on every side, as the console does. It was 20, so its content is 8 points narrower and starts 4 lower. **Not every paywall changes:** one with a stored `layout.padding` keeps its value, and the console editor stores one on every save (20 until now), so a paywall saved there looks the same. Set `layout.padding: 20` to keep the old look on the others. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).
- **Visible change on published onboarding flows (iOS):** a text style's `text_decoration` (`underline`, `line-through`, or both) is drawn on every surface that takes a text style, as on Android and in the console. Outside a paywall iOS ignored it. No API change.
- From the native SDKs: on Android, an onboarding step's content starts 16 under the top bar on a flow published under the newest placement rules (`placement_rules: 3`), as on iOS. Flows published before keep their place until they are published again. No API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- On an onboarding flow **published from now on** (`settings.placement_rules: 3`, set by the console on every publish), the row with the back control, the progress bar and the nav accessory ends where the console previews it. A flow published before keeps its row exactly as it is until it is published again. A bar placed in the row (`progress_placement: "nav_row"`) starts 60 points from the left edge and ends 16 from the right. Before, it runs from 75 to 24 on iOS and from 84 to 84 on Android, where a skip link, a pill or a step counter also sits 48 further in because room is kept for a close button that is not shown. The row's inset (`dismiss_button_style.inset`, 8 unset) still moves both ends. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding#the-top-bar).
- From the native SDKs: on an onboarding flow published from now on, a back sign written as a character (`‹`, `<`) sits in the middle of its place; the font put it lower. Size and weight stay, and a flow published before does not change. No API change.
- From the native SDKs: **a pending purchase never shows the paywall's failure banner.** A paywall purchase that ends
  pending (Ask to Buy on iOS, a Google Play `PENDING` purchase such as a slow payment method) has not failed: it completes
  later through `onPurchaseCompleted`. It no longer runs `post_purchase.on_failure` even when one is authored. The
  paywall stays open with its button enabled; `purchase_pending` and `onPaywallPurchaseFailed` with `errorType`
  `pending` are unchanged. No API change.
- From the native SDKs: **visible change on published surveys:** a survey with `appearance.dismiss_allowed: false` stays on screen until Submit: the iOS swipe down and Android Back are ignored. Unset or `true` is unchanged. No API change. See [Surveys](https://docs.appdna.ai/sdks/flutter/surveys).
- From the native SDKs: **visible change on published paywalls (iOS):** the price line under a `segmented_toggle` takes the plans section's authored price colour, as on Android. Unset is unchanged. No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).
- From the native SDKs: **visible change on published paywalls (iOS):** in a `single_hero` section only the selected plan draws the selected border; the hero loses it once another plan is chosen, as on Android. No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).
- From the native SDKs: **visible change on published paywalls (iOS):** in a `single_hero` section the hero's unstyled price leaves the accent once another plan is chosen, as on Android. No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).

### Fixed

- From the iOS SDK: a paywall opened from a Debug build on a real iPhone no longer crashes with "Thread stack size exceeded". Release builds were never affected. No API change.
- From the iOS SDK: a block whose object field arrives in the wrong shape (for example a button's `style` written as `"text"`) is drawn with that field ignored, as on Android. On iOS a row of a filled button and a text button used to draw only the first button. No API change.
- From the native SDKs: on Android, an onboarding step with no pinned button scrolls its content to the foot of the screen; long content was cut off above it. **Visible on published flows** with such steps. No API change.
- From the native SDKs this release wraps: on iOS a `single_hero` plans section heroes the default plan with a "More options" link to the other plans, as Android already did. No API change.
- From the native Android SDK: on Android, RevenueCat's Test Store purchase dialog (and any provider dialog that
  `purchases_flutter` or another provider shows on your app's Activity) appears over an AppDNA paywall. It was drawn
  under the paywall, which stayed on "Processing..." until it was closed. On Android an AppDNA paywall or onboarding
  flow also opens in your app's task now: with the Flutter template's `taskAffinity=""` it opened in a separate task.
  No API change.
- From the native SDKs: on Android, a `text` button is a bare label (no side padding, no 58dp minimum width), so an
  auto-width one in a row sits the row's `spacing` after the text beside it, as on iOS. No API change.
- From the native SDKs: a paywall legal line's `[label](appdna://restore)` link runs Restore Purchases when tapped (it
  opened as an address, which restored nothing). No API change.

## 1.0.33

### Changed
- Xcode 27: an iOS app with the SDK did not build, because Xcode 27 refuses a pod target below iOS 15.0 ("The iOS
  Simulator deployment target 'IPHONEOS_DEPLOYMENT_TARGET' is set to 11.0, but the range of supported deployment target
  versions is 15.0 to 27.2.x") and some of the SDK's pods, and Flutter's own, declare 9.0 to 14.0. The installation page
  has the `post_install` snippet that raises them. No code change.
- From the native SDKs: **on Android, some published designs look different after this update, with no republish.** A background gradient on an onboarding step, a survey or a styled container with unevenly spaced stops draws its colours at the positions you authored (they were spread evenly). Every survey gradient, on its background and its button, now spans the box it is drawn in (it ran over a fixed 1000 px), and so does a diagonal one on a step. Any paywall page gradient other than two colours at 0 and 100 draws every colour at its position (the second was stretched to the end and later ones were not drawn). In an onboarding flow published since the newer placement rules (November 2026), a child of a vertical `row` with both a width and a `horizontal_align` is drawn at its width (it filled the row). A paywall CTA section with its own padding, background or border draws its button at full height, with the section's box around it (the padding was taken out of the button). A paywall `image` or `spacer` section with its own padding keeps its full height too, so a small picture can appear where none was drawn. A "No thanks" text link on a paywall with a footer row is drawn above that row (it was below it). An onboarding image with a fixed width, a `height` and no `image_fit` fills its box and is cropped (the whole picture was drawn inside it). No API change.
- From the native SDKs: **on iOS, some published designs look different after this update, with no republish.** A background gradient on an onboarding step, a survey or a styled container draws its colours at the positions you authored (they were spread evenly). A paywall button with no `cta_height` is 56 points tall (about 52 before), and its label is bold when no `cta_font_weight` is set (semibold before). `carousel_cards` plan cards are 16 points wider and sit `card_gap` apart (12 when unset). **The default measurement ruler looks different:** all its ticks stand on one line with the numbers in a row below, and the selected tick is under the needle (the short ticks floated beside the long ones, and the selected tick was beside the needle). No API change.
- From the native SDKs this release wraps: the paywall's Back button (`dismiss.back`) is its own action, not the close.
  A Back tap emits `paywall_back` (no `paywall_close`), and `AppDNAPaywallDelegate` gains `onPaywallBack(paywallId)`,
  called before `onPaywallDismissed`. Shown from an onboarding flow, Back returns the user to the step that opened the
  paywall instead of taking the flow's dismiss route; shown on its own it closes the paywall. The new method has a
  default empty body, so existing delegates keep working. The native `DismissReason` enum gains a `back` case, which
  breaks an exhaustive `switch`/`when` in native host code. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).

### Added
- From the native SDKs: balanced title line breaks: an onboarding `heading` with `field_config.text_wrap: "balance"`, a survey whose `theme.text_wrap` is `"balance"` (its question titles) and an in-app message with `content.text_wrap: "balance"` wrap their titles close to equal, with no word alone on the last line; unset keeps the greedy wrap. No API change.
- `AppDNAOnboardingDelegate.onSignInRequested(String flowId, String stepId)` → `Future<bool>` (default `false`), for the new `sign_in` button action ("Open app sign-in", such as "I already have an account"). Answer `true` when your app opens its own sign-in: the flow closes without `onOnboardingDismissed`. With `false`, no answer or a late answer, the SDK opens the in-flow sign-in step the button names, or ends the flow as a dismissal.
- From the native SDKs: In dark appearance, a paywall or onboarding step with no page background (the system page) gets a dark value only where an authored colour would not read on the system's dark page: low-contrast text is lifted (hue kept), a vanishing button becomes a light one with a readable label, a vanishing border a visible one. Colours on their own fill and colours that already read are untouched; your own dark colours win; light appearance is unchanged. No API change.
- From the native SDKs: In-app messages in dark appearance draw a dark surface: a colour with no `content.dark` value gets a dark default (a light background becomes `#1C1C1E`, text that would not read becomes the readable light ink, a button that would vanish becomes `#F5F5F7`, a label that would not read on its button becomes the readable ink on it). A `content.dark` value still wins. A message whose background is already dark is unchanged; light appearance is unchanged. No API change.
- From the native SDKs: Content blocks inside an in-app message take their dark colours too: each block's own `dark` map is merged over it, then a colour that would not work on the dark message gets a derived one (near-neutral text becomes the matching light grey, coloured text keeps its hue and is lightened until it reads 4.5:1, a label is judged on its own fill, a light fill becomes `#2C2C2E`, an invisible stroke `#48484A`, a vanishing button `#F5F5F7`). No API change.
- From the native SDKs: An onboarding flow has a dark variant: in dark appearance every `dark` map in the flow (`settings.dark`, a step's `layout.dark`, any block, nested object or list item) is merged over its owner; `settings.dark.background` and a step's `layout.dark.background` are the dark page. The variant re-resolves when the appearance changes and keeps the step and the answers. A flow with no `dark` map draws as before. No API change.
- From the native SDKs: A paywall merges `layout.dark` over `layout` in dark appearance (`layout.dark.background` is the dark page), as it already did every `dark` map inside its drawn parts. No API change.
- From the native SDKs: An onboarding flow's `settings.content_padding` (the step's side inset) and `settings.block_spacing` (the gap between a zone's top-level blocks) are drawn when set; unset keeps the platform's own. A text field's `field_style.dark` colours draw in dark appearance. No API change.
- From the native SDKs: A paywall `promo_input` section draws its own look: `input_bg_color`, `input_border_color`, `input_text_color`, `input_placeholder_color`, `input_border_width`, `input_font_size`, `button_bg`, `button_text_color`, `button_font_size`, `button_font_weight`, with dark values through the section's `config.dark`; unset keeps today's field, each ink read off its own fill. No API change.
- From the native SDKs: A survey's free-text field draws the theme's `input_*` keys (fill, border, border width, focus border, text, placeholder, corner radius), in light and in the dark theme; unset keeps today's field. No API change.

### Changed
- `onMessageAction` and `onOnboardingCompleted` arrive once the SDK's screen is gone (the native SDKs now call them after the message or the flow has closed), so a route or dialog pushed from either callback stays up. No Dart API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).

### Fixed
- From the native iOS SDK: an app that lists `ai.appdna.sdk.eventUpload` in `BGTaskSchedulerPermittedIdentifiers` and never
  registers it could crash when it went to the background with events queued. It no longer
  does; the events are sent the next time the app is open. To turn background upload on, register it in your
  `AppDelegate`: see [installation](https://docs.appdna.ai/sdks/flutter/installation#optional-upload-events-in-the-background-on-ios).
- From the native Android SDK: a paywall CTA section with a `style.container` padding keeps its button's height. The padding was taken out of the button, so a 48 button drew 19 to 28 tall. The section's padding, background and border are now around everything in it (consent line, button, Restore, "No thanks", footer row), as the console draws it, and they no longer cut the button's glow. On iOS that box is still around the button only. An `image` or `spacer` section with a padding keeps its height as well; a small padded picture was not drawn at all. No API change.
- From the native Android SDK: a child of a vertical onboarding `row` with both an `element_width` (points, or a percentage below 100) and a `horizontal_align` keeps its width, placed by the row's `align_items`, as iOS and the console draw it; it was drawn as wide as the row. This applies to flows published since the newer placement rules (November 2026, `settings.placement_rules: 2`), with no republish; a flow published before then is unchanged until it is published again. No API change.
- From the native SDKs: on Android, a `text_link` dismiss ("No thanks") under a paywall CTA sits 8 dp below the button, inside its section, as the console previews it; it was a 48 dp row lower down. No API change.
- From the native SDKs: a full-content `segmented_toggle` draws an unselected segment's unauthored savings and trial lines in colours that read on its track. No API change.
- From the native SDKs: on Android, a `single_hero` plans section heroes the default plan, as iOS does (it heroed the first). No API change.
- From the native SDKs: on Android, a `row` keeps its authored `spacing` when `row_distribution` is `center` or `end`, and when its children take the whole row (`column_ratios`, filling columns, a filling vertical row), as iOS draws it. It was dropped for every distribution but `start`. A row with no spacing authored is unchanged.
- From the native SDKs: on Android, an onboarding `image` with a fixed `element_width` draws its authored `image_fit` (it was always contained) and, at a width of 32 to 40, its authored `height`. With `image_fit` unset, an image with both a fixed width (above 40) and a `height` now fills its box and is cropped (it was contained), as on iOS and in the console; with no `height` it is still contained. A width under 32 still draws in a 32dp box.
- An unauthored trial line (`trial_text_color` unset) whose accent is below WCAG AA on a light card is drawn in that accent darkened just enough to reach 4.5:1. A dark card, an accent that already reads and an authored colour look the same as before. Android's default `vertical_stack` card ignored an authored `trial_text_color` and now takes it. Shared fixture `dto_parsing/plan_offer_colours`.
- An unauthored savings line (`savings_text_color` unset) is drawn in a green that reads at WCAG AA on the plan's card. It was always `#22C55E`, which is 2.3:1 on white, so an unselected plan's "Save 53%" was hard to read on a light paywall. Now `#22C55E` stays wherever it reads (every dark card, so those paywalls look the same); otherwise the paywall accent is used where it reads, else the dark green `#166534`. The accordion and Android's default `vertical_stack` card used to ignore an authored `savings_text_color` and now take it. The console preview draws an unselected plan's savings line in this colour too, as the SDKs do; on `vertical_stack` and card layouts it used the card's text colour. Shared fixture `dto_parsing/plan_offer_colours`.
- From the native SDKs: on Android, an `orbiting_icons` loader item whose `icon` is a name (`sparkles`) draws its glyph, as iOS does, instead of printing the word. Emoji are unchanged; a name with no glyph draws nothing.
- From the native SDKs: Android leaves no half gap above and below a paywall's features list, as iOS draws it. No API change.
- A deep link that arrived before your Dart / JS deep-link delegate existed (a push that cold-launched the app) was lost.
  The native SDK now holds it and delivers it when you call `AppDNA.deepLinks.setDelegate`. The `shouldOpen` veto is registered first, so the held link goes through it.
- From the native SDKs: on Android, a paywall opens on its default plan with the CTA enabled, the close control shown (unless it has an authored delay) and the content below the status bar from its first frame; it used to flash a faded CTA with no plan and no close. No API change.
- From the native SDKs: on Android, a `Restore Purchases` link in a paywall `legal` row pinned to the bottom zone above the CTA restores when tapped (it did nothing). No API change.
- From the native SDKs: on Android, a one-tap `product_as_cta` plan in a paywall section pinned to the bottom zone buys when tapped, and a promo code in a pinned `promo_input` (or in the leading pane of a wide window) reaches the delegate instead of being refused. No API change.
- From the native SDKs: on Android, an unstyled paywall plan card matches iOS: the selected card is the brand accent at 10% over the page (it was grey on a white page), an unselected one white at 10% with a 1pt grey edge. No API change.
- From the native SDKs: Android draws a paywall testimonial's `author_style` on the `minimal` layout, as iOS does. No API change.
- From the native SDKs: on iOS, a paywall spacer section is the whole gap between its neighbours, as in the console (it drew 16pt more on each side). No API change.
- From the native SDKs: a block sized in points keeps its top margin outside its size, and an image with a px width and a height fills that box, as the console draws them. No API change.
- From the native SDKs: `answer_contains` on a multi-select question routes when the chosen list holds the value (it never matched on iOS or Android). No API change.
- From the native SDKs: on iOS, an authored `line_height` puts lines exactly `line_height x size` apart, as the console and Android do (they were about 0.19 x size further apart). No API change.
- From the native SDKs: a step leaves no gap above a `spacer` or a `divider`, as the console draws it (each stood 12pt lower). No API change.
- From the native SDKs: an onboarding date wheel's day and month columns loop, and a button gated on the wheel stays inactive until the user moves it (the wheel stores `<field_id>_untouched: true` beside the opening date until then). No API change.
- From the native SDKs: a block_style without a border_radius no longer clips its content (iOS), as in the console. No API change.
- From the native SDKs: on iOS, a page-sheet step with a cover background picture starts below the safe area again. No API change.
- From the native SDKs: on iOS, a divider inside a row keeps only its bottom margin, as in the console. No API change.
- From the native SDKs: on iOS, rating stars are the console's star_size squares, and horizontal_align leading/trailing place a block like left/right. No API change.
- From the native SDKs: on iOS, a stacked select option's wrapped centred title centres every line. No API change.
- From the native SDKs: the Lucide names `pencil` and `arrow-up-right` draw their icon on iOS and Android instead of a question mark. No API change.
- From the native SDKs: on iOS, an onboarding `spacer` with a `block_style` fill or border draws its box, as on Android. No API change.
- From the native SDKs: on iOS, an image with `bleed_top` as a paywall's first section reaches the top edge through the status bar, and a `stack` with no children and a `block_style` draws its own box, as on Android.
- From the native SDKs: one press leaves an onboarding step at most once. Tapping a `social_login` block's email provider calls the host twice (`email_login` and the older `social_login`), and each answer could move the flow; on Android the next step was skipped. Both calls are still made and the `social_login` answer decides, so a host that handles only `social_login` works as before and no host has to handle `email_login`; the `email_login` answer is used only when the `social_login` one does not move the flow on (a block, a stay, an unhandled reply). An answer for a step already left, or a flow already completed or dismissed, is ignored, and an identical tap still being answered is not sent again. No API change.
- From the native SDKs: a published onboarding block or message block whose `block_style` mixes negative and positive margins carries each negative side under `signed_margin_*` (with `0` under `margin_*` for older SDKs); the signed value is drawn where present. No API change.
- From the native SDKs: the named icon `fire` draws an outline flame, as the console does, instead of the colour emoji. No API change.
- From the native SDKs: Android draws a paywall's feature chips one text line tall, as iOS does (rows ~7dp closer). No API change.
- From the native SDKs: a paywall plan takes its own price weight on its card (`price_font_weight`); unset keeps today's price. No API change.
- From the native SDKs: on Android, an onboarding block's negative `block_style` margin now draws as on iOS (it lifts the block, or the next one, by that much) instead of being dropped, and a margin mixing negative and positive sides renders. No API change.
- From the native SDKs: a paywall's body stops at the pinned group's top edge on iOS as on Android, and a `cta` section's `pinned_overlays_body: true` runs it on under the group instead. No API change.
- From the native SDKs: a line chart's series badge pill (`series_badge_text`) draws its text dark on a light series `color` and white on a dark one. No API change.
- From the native SDKs: a paywall pinned panel's top inset (`pinned_panel_top_inset`, 0-40); unset keeps today's 20. No API change.
- From the native SDKs: a `stacked_pair` chart takes `value_font_weight` and `average_line_style` (`dotted`); unset keeps today's. No API change.
- From the native SDKs: a paywall close control on a rounded square in an authored fill (`dismiss.glyph_background: rounded_square`, `glyph_corner_radius`, `glyph_bg_color`), a shadow / glow under the CTA (`button_shadow_*`) and a header `top_inset`; unset keeps today's. No API change.
- From the native SDKs: an onboarding slider headline's stop can be an image (`{ image_url }`) and the other stops' opacity is authorable (`stop_icon_inactive_opacity`); unset keeps today's. No API change.
- From the native SDKs: a line chart's `compare_fill: above_baseline`, a fill only where the second line rises above its first value. No API change.
- From the native SDKs: a chart's top guide line can sit at an authored value (`grid_top_value`); unset keeps today's guide lines. No API change.
- From the native SDKs: a line chart's comparison fill, comparison caption offset and series badge (`compare_fill`, `compare_label_offset_*`, `series_badge_*`); unset keeps today's. No API change.
- From the native SDKs: a help glyph after a paywall footer note chip (`footer_note_help_icon`, `footer_note_help_color`, `footer_note_help_url`); unset draws none. No API change.
- From the native SDKs: a paywall consent checkbox's space above the button (`consent_gap`, 0-40); unset keeps today's. No API change.
- From the native SDKs: a paywall icon-disc timeline's step spacing (`step_gap`) and a per-item disc ring (`items[].icon_border_color`, `disc_border_width`); unset keeps today's. No API change.
- From the native SDKs: a paywall guarantee can be one inline row, the icon then the text (`guarantee_layout: inline`);
  unset keeps today's. No API change.
- From the native SDKs: a before/after `stacked_pair` chart can join its panels into one card with a divider
  (`panels_joined`, `divider_color`) and set each title line's weight (`title_font_weights`); unset keeps
  today's. No API change.
- From the native SDKs: a paywall icon-disc timeline takes `icon_style: outline`, drawing each disc glyph as its
  outline symbol, and a paywall footer note chip its icon (`footer_note_icon_style: outline`); unset keeps today's
  filled glyphs. No API change.
- From the native SDKs: an onboarding `input_password`'s show / hide eye takes `field_config.reveal_icon_color` and `reveal_icon_size` (12-40 pt); unset keeps today's eye. No API change.
- From the native SDKs: a paywall segmented capsule toggle takes one weight for every plan name
- From the native SDKs: a segmented progress bar can have unequal segments (`segment_weights`); unset keeps equal segments. No API change.
  (`segmented_font_weight`) and an icon-disc timeline its step body size (`item_subtitle_font_size`); unset keeps
  today's. No API change.
- From the native SDKs: a measurement ruler can shade its band from the leading edge to the needle
  (`ruler_fill_color`); unset keeps today's ruler. No API change.
- From the native SDKs: a measurement ruler takes its tick width, lengths, spacing and the unit label's weight
  (`tick_width`, `tick_height`, `major_tick_height`, `tick_spacing`, `unit_font_weight`); unset keeps today's ruler. No API change.
- From the native SDKs: a measurement ruler takes its centre needle's width and length (`needle_width`, `needle_height`); unset keeps today's needle. No API change.
- From the native SDKs: each onboarding `social_login` provider takes `icon_size` (10-48) for its glyph; unset keeps today's sizes. No API change.
- From the native SDKs: a headline slider takes `stop_icon_size` and `slider_track_inset`; unset keeps today's look. No API change.
- From the native SDKs: a measurement ruler's major ticks take their own colour (`major_tick_color`); unset keeps `tick_color`. No API change.
- From the native SDKs: each onboarding `social_login` provider takes `icon_spacing` (0-40), the space between its glyph and its label; unset keeps today's. No API change.
- From the native SDKs: a headline slider takes its thumb's size and drop shadow (`slider_thumb_size`, `slider_thumb_shadow_*`); unset keeps today's thumb. No API change.
- From the native SDKs: a date wheel's selection band takes its own colour (`wheel_band_color`); unset keeps the
  highlight at 10%. No API change.
- From the native SDKs: an onboarding orbiting-icons loader takes `progress_line_gap`, the space between its progress
  line and the orbit; unset keeps today's. No API change.
- From the native SDKs: an onboarding date wheel takes a larger band row (`wheel_selected_font_size`) and a
  vertical-only drum squash (`wheel_row_scale`); unset keeps today's wheel. No API change.
- From the native SDKs: a paywall icon-disc timeline's rail can continue below the last step, fading out
  (`connector_tail`); unset keeps today's rail. No API change.
- From the native SDKs: a paywall icon-disc timeline takes `title_inline`, and a stacked plans section takes
  `strikethrough_position: before_subtitle`; unset keeps both as today. No API change.
- From the native SDKs: a paywall plan takes its own name type on its card (`label_color`, `label_font_size`,
  `label_font_weight`); unset keeps today's name. No API change.
- From the native SDKs: a paywall `segmented_toggle` with `segmented_width: hug` takes `segmented_padding`, the space on
  each side of a plan name, to set its capsule control's width; unset keeps today's. No API change.
- From the native SDKs: a paywall `header` section's image takes alt text (`alt`), read as an image section's is:
  blank is decorative. No API change.
- From the native SDKs: an onboarding `input_select` takes `display_style: "wheel"`, a single-choice spinning wheel of
  its option labels (`wheel_visible_rows`, `wheel_row_height`, `wheel_font_size`, `wheel_band_color`). No API change.
- From the native SDKs: an onboarding `calendar_month` takes `weekday_format`, `weekday_font_size`, `day_font_size`,
  `month_label_font_size`, `month_label_font_weight` and `month_label_chevron` in `field_config`; unset keeps today's look. No API change.
- From the native SDKs: a grid onboarding `input_select` tile takes `field_config.grid_cell_vertical_alignment`
  (`top`, `center`, `bottom`); unset is `center` on both platforms (Android used to pin the content to the top). No API change.
- From the native SDKs: an onboarding step takes `progress_override` (0-1): the continuous progress bar is drawn that
  full on the step instead of by the step count; unset keeps the count. No API change.
- From the native SDKs: an onboarding `button` takes `field_config.button_underline: true`, which underlines its label
  (never its icon) on every variant, a link-style "Log in"; unset keeps today's look. No API change.
- From the native SDKs: an onboarding `button` takes a drop shadow on its own shape (`field_config.button_shadow_color`,
  `button_shadow_blur`, `button_shadow_x`, `button_shadow_y`), active and inactive alike, never on a `text` button; unset
  keeps today's look. No API change.
- From the native SDKs: a consent-gated paywall CTA takes `cta_disabled_bg_color` / `cta_disabled_text_color` on the
  `cta` section, drawn unfaded while the unticked box gates it; unset keeps the fade. No API change.
- From the native SDKs: any onboarding block takes `field_config.rotation`, and a `stack` child takes
  `stack_offset_x` / `stack_offset_y` (a nudge that may reach past the stack's edge); unset keeps today's look. No API change.
- From the native SDKs: a child of an onboarding `stack` takes `field_config.stack_align` (one of nine places), which
  wins over the stack's alignment for that child; unset keeps it. No API change.
- From the native SDKs: an onboarding `timeline` block can draw its items as cards joined by the connector
  (`field_config.item_card_color` & co) and take `line_width`; unset keeps the dots-and-line timeline. No API change.
- From the native SDKs: an onboarding `carousel` block takes `field_config.peek` (the next page shown at the trailing
  edge), `spacing` and `show_indicators: false`; unset keeps one full-width page with dots. No API change.
- From the native SDKs: an onboarding `row` with a fill, border or blur takes `field_config.row_padding` (0-48) for
  its inner inset; set, the children are clipped to its corners so a filled child runs flush to the card's edge
  (unset keeps 12 inside a border, else 0). No API change.
- From the native SDKs: an onboarding select's round radio takes `field_config.radio_size` (diameter, default 22) and
  `field_config.radio_stroke_width` (default 2), drawn in `radio_border_color` once either is set (unset keeps today's
  radio). No API change.
- From the native SDKs: an onboarding stacked select takes `field_config.option_indicator_gap` (points, 0-40), the
  space between the radio or checkbox and the rest of its row; unset keeps the row's spacing. No API change.
- From the native SDKs: an onboarding `agreement` takes `field_config.checkbox_corner_radius` (points, 0-11; unset 6)
  and `field_config.agreement_font_size` (points, 10-24) for its consent text; unset keeps today's look. No API change.
- From the native SDKs: an onboarding `date_wheel_picker` takes `field_config.wheel_selected_font_weight` (100-900)
  for the row in its band (unset keeps it bold), and on Android an authored `font_size` now sizes every row, as on
  iOS. No API change.
- From the native SDKs: an onboarding `rating`'s stars and label line up on the side its `horizontal_align` names,
  inside the block too (they were always centred within it); unset keeps them centred. No API change.
- From the native SDKs: an onboarding select's unselected disc (`radio_unselected_fill_color`) takes `radio_size`
  when it is set, matching the selected ring (it was a fixed 22); unset keeps 22. No API change.
- From the native SDKs: an onboarding step takes `content_on_nav_row: true`, starting its content at the top of the
  chrome rows (drawn over it), so a title can sit beside the back chevron; unset keeps it below. No API change.
- From the native SDKs: a segmented onboarding `progress_bar` takes `field_config.segment_fill: "proportional"` (the fill
  can end part-way through a segment, to `progress_value`) and `field_config.segment_track_shape: "capsule"` (rounded
  outer ends, square inner ends); unset keeps whole, individually rounded segments. No API change.
- From the native SDKs: each onboarding `social_login` provider takes `font_weight` (100-900, rounded to the nearest
  100) for its label; unset keeps semibold. No API change.
- From the native SDKs: an onboarding nav-row icon button takes `button_size` (the circle) and `border_width` (the
  ring). Unset draws today's 32 / 1.5. No API change.
- From the native SDKs: an onboarding flow takes `settings.nav_divider` (`color`, `thickness`), a hairline across
  the full width under the chrome; a step can replace or hide it. Unset draws no line. No API change.
- From the native SDKs: an onboarding step takes `bottom_zone_floats: true`, floating its pinned CTA over the scrolling
  content (which runs on under it), with an optional `bottom_zone_fade`. Unset keeps today's layout. No API change.
- From the native SDKs: an onboarding `date_wheel_picker` takes `field_config.wheel_band_shape: "capsule"` and
  `field_config.wheel_column_layout: "packed"` with `field_config.wheel_column_gap` (0-80, default 24): a capsule band and
  content-wide, centred columns; unset keeps the radius-8 band and even columns. No API change.
- From the native SDKs: an onboarding `date_wheel_picker` takes `field_config.wheel_row_height` (24-60) and
  `field_config.wheel_row_angle` (0-30 degrees per row), bending the rows round a drum; unset keeps the flat wheel.
  No API change.
- From the native SDKs: an onboarding `date_wheel_picker` takes `field_config.wheel_column_order` (`dmy`, `mdy` or
  `ymd`) to fix the order of its day, month and year columns, and `field_config.wheel_month_format: "full"` to name
  the months in full (unset keeps the locale's order and the short names). No API change.
- From the native SDKs: a paywall's content can fade into its pinned button area (`pinned_fade_color`, `pinned_fade_height` on the `cta` section). No API change.
- From the native SDKs: a paywall consent checkbox's ring takes its own colour and width (`consent_checkbox_border_color`, `consent_checkbox_border_width`); unset keeps today's ring. No API change.
- From the native SDKs: a paywall consent checkbox can be round and sized, and the CTA it gates need not be faded (`consent_checkbox_shape`, `consent_checkbox_size`, `consent_dims_cta`). No API change.
- From the native SDKs: a paywall close control can be a bare glyph, a ringed glyph or three dots (`dismiss.glyph_background`, `dismiss.glyph`). No API change.
- From the native SDKs: a paywall CTA button takes a height (`cta_height` on the `cta` section, 36–80). No API change.
- From the native SDKs: a paywall CTA button can have pointed ends (`cta_shape: "pointed"`, a hexagon). No API change.
- From the native SDKs: a paywall `text_link` dismiss and an extra button take a font weight (`dismiss.font_weight`, `extra_buttons[].font_weight`). No API change.
- From the native SDKs: a paywall CTA button can draw a chunky "3D" bottom edge (`border_bottom_width`, `border_bottom_color` on the `cta` section). No API change.
- From the native SDKs: a paywall CTA's second line can sit under the button, outside it (`cta_subtitle_position: "below"`). No API change.
- From the native SDKs: a paywall `image` section takes `bleed_top: true`, which runs a first-section hero up under
  the status bar with no band above it. No API change.
- From the native SDKs: a paywall `header` section takes a tier badge (`badge_text`, drawn as a filled pill above
  or beside the title; unset draws none). No API change.
- From the native SDKs: a paywall `image` section takes `image_frame: "phone"`: the image is drawn as a phone's
  screen inside a device frame, cut off at the section's foot (unset keeps the flat image). No API change.
- From the native SDKs: a paywall `features` section takes `layout_type: "centered"`: every row is centred in the
  section, its icon beside centre-aligned text (unset keeps the leading list). No API change.
- From the native SDKs: a paywall `segmented_toggle` takes `segmented_height` and `segmented_font_size` to size its capsule
  control; unset keeps today's size. No API change.
- From the native SDKs: paywall plan cards and `grouped_list` rows take `radio_style` (`dot`), `radio_unselected_style`
  (`filled`) and `radio_size` for the selection indicator; unset keeps today's circle. No API change.
- From the native SDKs: onboarding `rich_text`, a `heading` with a colour run and an `agreement` take
  `field_config.link_underline: false` to draw their links with no underline, and a paywall `legal` section takes
  `link_underline: false` the same way (unset keeps the underline). No API change.
- From the native SDKs: an onboarding `input_password` block takes `field_config.show_reveal_toggle: false` to draw no
  show / hide toggle (unset keeps it). No API change.
- From the native SDKs: an onboarding back glyph authored as a leftwards arrow (`settings.back_button_style.icon`: `←`
  or `⟵`) is drawn as a line arrow `icon_size` wide, instead of the font's arrow, whose width is the font's own. No API change.
- From the native SDKs: a paywall `features` section's columns and row gap (`feature_columns`, `feature_gap`) now draw on Android as on iOS. No API change.
- From the Android SDK: a `social_login` press is no longer held by the step's required fields, as on iOS. The step still
  waits for your `onBeforeStepAdvance` answer. No API change.
- From the native SDKs: `tap_anywhere_advances` and `auto_advance_seconds` no longer move the flow past a step with a
  sign-in action. No API change.
- From the native iOS SDK: a keychain that refuses a read or write no longer drops the anonymous id and the identified
  user across a relaunch (they are also kept in the SDK's own UserDefaults suite, and the failure is logged). No API change.
- From the native SDKs: a purchase made on a paywall shown inside a running experiment is sent to the AppDNA server
  with its `experiment_id` (either bucket) as well as its `paywall_id`, so the subscription is attributed to both. No
  API change.
- From the native SDKs: a survey's response is sent and `survey_completed` is tracked at Submit, while the thank-you is
  on screen, once. `onSurveyCompleted` is called at Submit on Android, and on iOS once the survey has left the screen, so
  a screen you show from it stays up. With a thank-you animation the released SDKs sent the response 2.5 s later, and leaving in between
  could lose the response (killing the app; on Android also Back, a tap outside or a theme change). Closing the thank-you early is never reported as a dismissal. A review
  prompt or a feedback form waits until the thank-you has closed, and so do in-app message triggers. No API change.
- From the native iOS SDK: a subscription bought before your app had the AppDNA SDK could be reported as a NEW purchase (`purchase_completed`
  with its price, `subscription_started`, `onPurchaseCompleted`) when it renewed while the app was open. It no longer is.
  Released versions do this once per subscriber; purchases reported earlier are not corrected by the update. No API change.
- From the native iOS SDK: an Ask to Buy or interrupted purchase that is approved while the SDK is starting is now reported
  (`purchase_completed`, `onPurchaseCompleted`): the SDK listens to StoreKit from the start instead of after its first
  subscription check. A transaction StoreKit cannot verify is still skipped, and now logs a warning. No API change.
- From the native iOS SDK: a survey swiped away before Submit is reported (`survey_dismissed`, `onSurveyDismissed`) and no longer stops every
  later survey from showing until the app is relaunched.
- From the native SDKs: a button gated on an Agreement that holds several consents (`cta_dependencies`) now turns active
  as its consents are ticked; it stayed inactive with every box ticked. No API change.

### Added
- `shouldOpen`, `shouldShowMessage` and `onScreenAction` return `FutureOr<bool>`: a host can answer later (await a
  sign-in check) instead of only synchronously, as on React Native. An override that returns `bool` keeps compiling.
- From the native SDKs: links to screens in your own app go to `AppDNA.deepLinks.setDelegate`'s `onDeepLinkReceived`
  from every surface (push, in-app message, onboarding, paywall, AppDNA screen), with `appdna_source` in `params`; with
  no delegate the system opens them. See [Deep links](https://docs.appdna.ai/sdks/flutter/deep-links#opening-screens-in-your-app).
- `AppDNAOptions(appleSignInOnAndroid: true)` (Android only, default false): your app runs Sign in with Apple on Android
  (Apple's web flow), so an onboarding Social Login block draws its Apple button there. Unset, it stays hidden on
  Android, as before. iOS always draws it. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs this release wraps: dark mode colours for onboarding flows (`settings.dark`) and paywalls (a
  `dark` map beside the button and plan-card colours). Configured in the console; no API change. See
  [Paywall](https://docs.appdna.ai/sdks/flutter/paywall).
- From the native SDKs this release wraps: a `social_login` block can draw its providers as round icon-only buttons in one row (`provider_layout: "icon_row"`). Configured in the console; no API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs this release wraps: a button with `cta_dependencies` can stay hidden until they hold (`cta_unmet_display: "hidden"`). Configured in the console; no API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs this release wraps: a button drawn inactive can draw its label and icon in their own colour (`cta_disabled_text_color`). Configured in the console; no API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs this release wraps: a `social_login` provider takes `show_icon` (an envelope on the email button, or no glyph). Configured in the console; no API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs this release wraps: an `orbiting_icons` loader can hold still (`orbit_duration_ms: 0`) and draw a thin progress line above the orbit (`show_progress_line`). Configured in the console; no API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs this release wraps: a text input or location input can centre or right-align its placeholder and text (`field_config.input_text_align`). Configured in the console; no API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs this release wraps: a stacked select can draw its unselected radios as filled discs (`field_config.radio_unselected_fill_color`). Configured in the console; no API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- The native SDKs draw a `chart` with `chart_type: "stacked_pair"` (a before / after pair of stacked-bar panels); nothing to call from this package.
- From the native SDKs: `settings.sign_in_test_mode` on an onboarding flow, honoured only with the sandbox environment and
  an `adn_test_` key. Off by default. No API change.
- With no onboarding delegate, a step webhook may still answer the Social Login element's email provider (`email_login`): it carries no credential and only opens your app's own form. Every other sign-in or account action still needs `onBeforeStepAdvance`.
- Sign-in inside onboarding: answer `onBeforeStepAdvance` with type `complete` or `completeWithDeepLink` (with `url`). The
  flow ends and the link (or the pressed button's "After sign-in, open") opens. "Forgot password?" can open its own step.
- From the native SDKs this release wraps: an onboarding flow's `settings.status_bar_scrim: false` turns off the shade
  Android draws behind the status bar on a photo or dark step, so the background reaches the top edge as on iOS.
  Configured in the console; no API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).
- From the native SDKs this release wraps: a survey question starts at the top under a header bar or the progress bar, and `image_position: "trailing"` draws its image beside the title. No API change. See [Surveys](https://docs.appdna.ai/sdks/flutter/surveys#rich-media).
- An in-app message's close control can sit top-left (`content.close_button_position: leading`). See [In-app messages](https://docs.appdna.ai/sdks/flutter/in-app-messages#close-button-corner).
- From the native SDKs this release wraps: survey info text, a `multi_choice` selection limit with its counter, and a header bar. No Dart API change. See [Surveys](https://docs.appdna.ai/sdks/flutter/surveys#info-text-selection-limits-and-a-header-bar).
- From the native SDKs this release wraps: a full-width plan badge strip, a grouped plan list and an edge-to-edge
  paywall image. Configured in the console; no API change. See
  [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall#full-width-plan-badge-grouped-plan-list-and-edge-to-edge-image).
- From the native SDKs this release wraps: a comparison table content block for onboarding and messages. No API
  change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding#comparison-table-block).
- From the native SDKs this release wraps: a paywall FAQ section (questions that expand to their answers). No API
  change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall#faq-section).
- From the native SDKs this release wraps: a ruler-style onboarding slider (`field_config.slider_style: "ruler"`).
  No API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding#ruler-style-slider).
- From the native SDKs this release wraps: survey choice options drawn as wrapping chips or a two-column grid
  (`choice_config.display_style`). Configured in the console; no API change. See
  [Surveys](https://docs.appdna.ai/sdks/flutter/surveys#option-layout-rows-chips-or-grid).
- From the native SDKs this release wraps: award laurels, big-number stats and a press-logo row as a `social_proof` content block and as paywall `social_proof` sub-types `award` / `stats` / `logos`. No Dart API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding#social-proof-awards-stats-logos).
- From the native SDKs this release wraps: a **`chart` block and paywall section** (a line or bar graph of 2–12
  labelled points with an optional highlighted point) on onboarding steps, in-app message content blocks and paywalls.
  No API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding#chart).
- From the native SDKs this release wraps: paywall packs (consumables and add-ons) with a large count, a per-unit
  price in the user's currency, and a `{price}` token in the button text. Configured in the console; no API change.
  See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall#packs-consumables-and-add-ons).
- From the native SDKs this release wraps: several survey questions on one screen (consecutive questions with the
  same `page` share a screen and one Next). Configured in the console; no API change. See
  [Surveys](https://docs.appdna.ai/sdks/flutter/surveys#several-questions-on-one-screen).
- `AppDNA.billing.setPurchaseController(...)`: keep RevenueCat or Adapty (their Flutter SDKs) for purchases and let
  AppDNA paywalls buy through them. The native SDK calls your controller for a paywall plan tap and the restore button.
- From the native SDKs this release wraps: a paywall whose body is longer than the screen draws a scroll cue (a short
  fade with a small down chevron) above the pinned CTA while more of the body is below. No API change. See
  [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).
- From the native SDKs this release wraps: inline rich text (bold, italic, underline, colour and link spans) in
  paywall, message and survey text; a paywall or modal message presented as a bottom sheet or a centred card; content
  blocks in an in-app message; and a survey question subtitle. Configured in the console; no API change. See
  [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall), [In-app messages](https://docs.appdna.ai/sdks/flutter/in-app-messages)
  and [Surveys](https://docs.appdna.ai/sdks/flutter/surveys).

### Fixed
- From the native SDKs this release wraps: the paywall close button no longer covers a first section that is not a
  header or a hero image. No API change.
- From the native SDKs this release wraps: a modal or fullscreen in-app message taller than the screen scrolls its
  copy and keeps its buttons pinned and tappable at the foot, instead of pushing the CTA off screen. No API change.
  See [In-app messages](https://docs.appdna.ai/sdks/flutter/in-app-messages#long-content).
- From the native SDKs this release wraps: a numbered list's numbers are drawn at full strength in the list's text
  colour, so they meet WCAG AA contrast. No API change.
- From the native SDKs this release wraps: the `radio_list` plan style draws rounded rows with the authored selected
  colours, a larger price and the trial and savings lines; new `trial_text_color` / `savings_text_color` on the plans
  section. No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).
- From the native SDKs this release wraps: unstyled placeholders, loading-checklist rows and survey / message captions
  meet a 4.5:1 contrast. No API change.
- From the native SDKs this release wraps: a paywall icon grid draws picker icon names (`zap`, `check`) as icons.
  No API change.
- From the native SDKs this release wraps: an unstyled testimonial card on a dark paywall is readable (a faint tint
  instead of a near-white card under light text). No API change.

## Unreleased

### Added
- From the native SDKs: a card-layout `timeline` item can draw an image in its disc (`timeline_items[].image_url`).

## Unreleased

### Fixed
- From the Android SDK: an unknown icon name draws a tinted question-mark circle, as on iOS (it was a plain "?").

## 1.0.32

### Added
- From the native SDKs this release wraps, an emoji-scale question can show captions under its first and last face
  (`emoji_config.low_label` / `high_label`). No API change.

### Changed
- Wraps iOS SDK 1.0.94 and Android SDK 1.0.66: surveys and in-app messages take their chrome (option borders, the
  selected state, the progress track, a 52pt button and a 44pt close target) from their own colours. New survey theme
  keys and message content keys are listed on the [Surveys](https://docs.appdna.ai/sdks/flutter/surveys) and
  [In-app messages](https://docs.appdna.ai/sdks/flutter/in-app-messages) pages. No API change.

## 1.0.31

### Fixed
- From the native SDKs this release wraps (iOS 1.0.93, Android 1.0.65), a Lottie block saved before its playback rate
  moved to `lottie_speed` plays at the number it carries under `speed`, and a social-proof section whose
  `review_count` is display text keeps the rest of the section on iOS. Android no longer reports a comparison table's
  header-list `columns` as a dropped value. No API change. See [Rich media](https://docs.appdna.ai/sdks/flutter/rich-media).

### Changed
- From the native SDKs this release wraps (iOS 1.0.93, Android 1.0.65), a paywall with no `post_purchase.on_success`
  closes itself 2 s after a successful purchase, if your app has not already closed it, and `onPaywallDismissed`
  fires. On iOS, the SDK's own close no longer closes the screen the paywall was presented from. No API change. See
  [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).

## 1.0.30

### Fixed
- An onboarding next-step rule whose target is a step of the same flow goes to that step when the step's id begins
  with `screen_` (how the Console names the steps it creates), instead of ending the flow, from the native SDKs this
  release wraps. No API change. See [Onboarding](https://docs.appdna.ai/sdks/flutter/onboarding).

## 1.0.29

### Fixed
- A plan's `{{savings_percent}}` no longer overstates the saving when an authored price writes its currency in letters
  between the amount and its unit (`"25,00 zł per month"` against `"29,99 zł per month"` now reads 16%, not 93%), from the
  native SDKs this release wraps. No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).

## 1.0.28

### Fixed
- A plan's badge is drawn in the `pill_selector`, `segmented_toggle` and `product_as_cta` plan layouts on both
  platforms, from the native SDKs this release wraps. No API change. See [Paywalls](https://docs.appdna.ai/sdks/flutter/paywall).

## 1.0.27

### Added
- In-app messages honour segment targeting (`segments` / `exclude_segments`, membership resolved by AppDNA for the
  current user), from the native SDKs this release wraps. Until the user's membership has arrived, a message with
  segments is not shown. No API change. See [In-app messages](https://docs.appdna.ai/sdks/flutter/in-app-messages).

### Fixed
- A `{{savings_percent}}` badge on a plan whose authored price is a per-month figure (`"$5.00/mo"` on an annual plan) states the real saving ("save 74%" against $19.99/mo, not "save 97%"), from the native SDKs this release wraps. No API change.

## 1.0.26

### Fixed
- Audience rules: `gte` and `lte` no longer match a user who has no value for the trait, or a value that is not a number, from the native SDKs this release wraps. No API change.

### Added
- Android: the plugin lists the native SDK's public fallback repository, `https://us-east1-maven.pkg.dev/pure-tracer-487109-m9/appdna-sdk`, after `mavenCentral()`. Add the
  same line to your app's Android repositories so it resolves a native release Maven Central has not shown yet.
  See [Fallback repository](https://docs.appdna.ai/sdks/flutter/installation#fallback-repository-artifact-registry).
- In-app messages and surveys honour audience rules (user traits and install attribution), from the native SDKs this
  release wraps: a message or survey with rules triggers only for a user they match, and presenting a survey by
  placement skips one whose rules do not match. No API change. See
  [Target content by acquisition source](https://docs.appdna.ai/sdks/flutter/api-reference#target-content-by-acquisition-source).
- `AppDNA.setAttribution(map)` and `AppDNA.waitForAttribution({timeoutMs})` → `Future<bool>`: hand AppDNA the
  attribution your MMP's on-device callback delivers, so audience rules can target any acquisition field on the first
  launch. See
  [Target content by acquisition source](https://docs.appdna.ai/sdks/flutter/api-reference#target-content-by-acquisition-source).
- `AppDNA.getAnonymousId()` → `Future<String?>`: the anonymous ID AppDNA keys this install's events by. Pass it to your
  mobile measurement partner (AppsFlyer, Adjust, Singular) as its customer user ID before the MMP starts. Stable for
  the life of the install; `null` on Android until `configure` has been called. See
  [Mobile measurement partners](https://docs.appdna.ai/sdks/flutter/api-reference#mobile-measurement-partners).

## 1.0.25

### Added
- Events from onboarding flows, paywalls, in-app messages and surveys carry `content_version` and, while an item shows
  another item's content (Serve instead), `content_source_id`, from the native SDK this release wraps. No API change.
  `PaywallContext.customData` cannot set either key.

## 1.0.24

Feature parity: iOS 1.0.86. Wraps iOS 1.0.86 / Android 1.0.58.

### Added

- **A plan badge can be a gradient (native iOS 1.0.86 / Android).** `badge_gradient` on a paywall's plans section fills
  every plan badge with a linear gradient; without it the badge keeps its solid `badge_bg_color`. No API change.

- **Onboarding links open in a Custom Tab on Android (native Android).** As iOS opens them in its in-app browser. The
  native Android SDK now depends on `androidx.browser`; no API change.

- **Sheets inside a step (native iOS 1.0.86 / Android).** A step's sheets slide up over it, opened by a button or by
  Continue; their answers are the step's and arrive in `onBeforeStepAdvance` / `onOnboardingCompleted`. No API change.

- **`onValidateInput` on the onboarding delegate (native iOS 1.0.86 / Android 1.0.58).** A text input set to "Check
  with your app" in the console asks your app whether its value is acceptable; answer
  `{status: 'valid' | 'invalid', message?}` or null for no answer. Not implementing it gives a plain text input. The
  bridge waits the field's own timeout. See Onboarding → Checking a value with your backend.

- **Social Login draws Meta's official Facebook mark (native iOS 1.0.86 / Android).** The blue mark on a light or
  outlined button, the white mark on a dark fill. No API change.

- **Part of a heading in its own colour, and Justify for headings and rich text (native iOS 1.0.86 / Android).** No
  API change.

- **One Agreement element can hold up to five consents (native iOS 1.0.86 / Android).** Each answer arrives in the
  step's responses as its own boolean, `<field_id>.<consent_id>`. No API change.

- **A generated message's or paywall's animation and video play (native iOS 1.0.86 / Android).** The native
  renderers draw an in-app video hero in a modal on iOS too, play an autoplaying paywall video section with no controls,
  and treat a blank animation or video URL as no media. Nothing changes in this package's API.

- **A Share button action (native iOS 1.0.86 / Android 1.0.58).** Onboarding buttons, in-app message CTAs and
  paywall extra buttons can open the phone's share sheet with text and an optional link set in the console. The
  native SDK does it; no API change.
- **`AppDNA.push.setSdkDisplaysForwardedMessages(enabled)`** (Android; does nothing on iOS). An app that forwards
  every AppDNA message from its own Firebase messaging handler can let the native SDK display what it forwards;
  AppDNA then sends the device data-only messages, so deliveries are confirmed in the background too.
- **Push deliveries are confirmed by the device** (native SDKs: iOS 1.0.86, Android). On Android the native
  messaging service confirms AppDNA pushes in the background too (AppDNA sends it data-only messages); on iOS the
  AppDNA Notification Service Extension confirms a push that arrives while the app is closed, and, with an App Group
  named under `AppDNAAppGroup`, hands it to the app for `push_delivered`. Nothing changes in the wrapper's API.

- **A step that advances by itself can show a countdown** (native SDKs: iOS 1.0.86, Android 1.0.58). `auto_advance_indicator` on the step; drawn by the native step host. Nothing changes in the wrapper's API.
- **A button can depend on other elements on its screen** (native SDKs). `field_config.cta_dependencies` keeps a
  button inactive in the native renderer until the named conditions hold. Nothing changes in the wrapper's API.
- **A Select that advances on the pick can ask first** (native SDKs). `field_config.advance_confirm` opens a
  confirmation dialog in the native renderer before the step moves on. Nothing changes in the wrapper's API.
- **A Select can say whether the pick was right** (native SDKs). `field_config.correct_values` marks the correct
  option(s) and the native renderer shows a right or wrong message under the options once the user has answered.
  Nothing changes in the wrapper's API.
- **An "Add widget to home screen" button action** (native SDKs: iOS 1.0.86, Android 1.0.58). On Android the
  native SDK asks the launcher to pin the app's own home-screen widget; on iOS, where no app can add a widget, it
  shows the how-to sheet written in the console. The step then advances with `widget_status` (`added`,
  `not_added` or `unavailable`) in its answers. The widget itself lives in the native projects (a WidgetKit
  extension in `ios/`, an `AppWidgetProvider` in `android/`); nothing changes in the wrapper's API.
- **Consent signal (native iOS 1.0.86 / Android).** The native SDKs now send AppDNA one consent signal when the
  analytics decision is set or changes, when the user changes while declined, and at each launch while declined,
  so the server can honour the decision on messages it sends. No API change: `setConsent` works as before, and it
  can now be called before `configure`.

- **A Select or segmented question can start with an author-set answer** (native SDKs: iOS 1.0.86, Android 1.0.58).
  `field_config.default_value` is drawn selected and recorded as the answer when the question shows, so it arrives in
  the step's responses as if tapped. A restored or host-set answer wins. Nothing changes in the wrapper's API.

### Changed

- **A stack child's width is honoured on both platforms (native iOS 1.0.86 / Android).** Flows published from now on.
  No API change.

- **An unaligned block narrower than its row is centred on both platforms (native iOS 1.0.86 / Android).** Applies to
  flows published from now on; a flow published before keeps its placement until it is published again. No API change.

- **The first-launch deferred-link check reads the pasteboard / clipboard only when it holds a link (native iOS
  1.0.86 / Android).** Text that is not a link is never read, so iOS shows no "Allow Paste?" prompt and Android 12+
  shows no "pasted" toast for it. A web page should copy `https://yourapp.com/install?appdna_visitor=<id>`; iOS no
  longer reads the older `appdna:visitor:<id>` text. No API change.

- **Every date picker works in the app's time zone, a date-only one too (native iOS 1.0.86 / Android).** Its opening
  day, `today` / relative bounds and `allow_past` / `allow_future` follow the app's zone; a form step's time and
  date-and-time fields store the wall time in that zone with its offset. Nothing changes in this package's API.

- **An image with no description is decorative, and screen readers skip it.** An onboarding image block, a
  paywall image section or a screen image section whose Alt text is blank or unset is now hidden from VoiceOver and TalkBack
  (it was announced as "Image", or with no description); one with Alt text is read as that text, as an image. An
  in-app message's image and a survey question's image have no description field, so they are always skipped.

- **On a wide window, a surface is a centred column, and a wide landscape window splits it** (native SDKs: iOS
  1.0.86, Android 1.0.58). Onboarding steps, paywalls, full-screen messages and surveys are at most 560 points wide; a
  landscape tablet or unfolded foldable shows a step's visual, a paywall's pitch or a message's hero beside the rest.
  A resize, fold or rotation keeps the step, the answers and the selected plan. Nothing changes in the wrapper's API.

- **A required segmented question starts with nothing selected** (native SDKs). Continue waits for a pick; an
  optional one still starts on its first option. Nothing changes in the wrapper's API.

### Fixed

- **Android: system Back on an onboarding step goes to the previous step (native Android).** As the flow's back
  arrow does; it closed the whole flow. No API change.

- **A long segmented answer wraps to two lines on both platforms (native iOS 1.0.86 / Android).** No API change.

- **A bare-number `element_width` / `element_height` is points on both platforms (native iOS 1.0.86 / Android).** No
  API change.

- **A text input's focused and error border colours follow one rule on both platforms (native iOS 1.0.86 / Android).**
  No API change.

- **A selected segment's fill covers its whole cell when a neighbour's label wraps (native Android).** No API change.

- **A "link" button inside an option's bottom sheet opens on iOS too (native iOS 1.0.86).** It already opened on
  Android. No API change.

- **"Maybe later" on a permission step no longer raises the OS permission prompt (native iOS 1.0.86 / Android).** On
  a permission step that has a `permission` button, a decline button authored as `next` now advances without asking.
  No API change.

- **Text inputs are named for VoiceOver and TalkBack (native iOS 1.0.86 / Android).** Each onboarding text input
  carries its label, else its placeholder, as its accessibility name. Nothing changes in this package's API.

- **A required field's asterisk trails a wrapped label (native iOS 1.0.86 / Android).** Nothing changes in this
  package's API.

- **The selected segment of `input_segmented` draws its authored colour (native iOS 1.0.86 / Android).** It was the
  system grey on iOS. Nothing changes in this package's API.

- **A chip is as wide as its label, on one line (native iOS 1.0.86 / Android).** `input_chips` no longer splits a
  label inside an equal grid cell on iOS. Nothing changes in this package's API.

- **`survey_question_answered` is sent once per question, not once per keystroke (native iOS 1.0.86 / Android).** A
  typed answer is sent when the user moves on with Next or Submit. Nothing changes in this package's API.

- **A survey stays above the keyboard while an answer is typed (native Android).** The native renderer moves a
  bottom-sheet or modal survey up when the keyboard opens for a free-text question, so Submit stays tappable; it was
  covered, and a tap there typed a letter. Nothing changes in this package's API.

- **A queued event batch is deleted only when the server refuses its content** (native iOS 1.0.86 / Android). A 401,
  403, 404, or an error page from a tunnel or proxy in front of the API, keeps the events instead of deleting them; only
  a 400, 413 or 422 carrying the AppDNA API's JSON error body drops a batch, counted. The native SDK does it; no API
  change. The consent signal follows the same rule: a 401 / 403 / 404 or a
  proxy's page is retried instead of dropping the signal until the next launch.

- **An in-app message triggered while the app is in the background is shown when the user opens the app** (native SDKs). A message whose trigger event fires during a background launch (a silent push, a background task) was drawn into the background scene on iOS, counted shown while nobody could see it, and dropped on Android. Both now hold it and show it the next time the app comes to the foreground, if it is still published, inside its dates and allowed by its frequency. Nothing changes in the wrapper's API.
- **The Date Picker draws the style chosen in the console, and can pick a range of days** (native SDKs): `picker_variant` is honoured on Android, an inline Date field draws its variant, and `selection_mode: "range"` answers `start/end` with `_start`, `_end` and `_days`. Nothing changes in the wrapper's API.
- **A linear style for the measurement wheel picker** (native SDKs): `measurement_style: "linear"`, a vertical slider beside the value with one locked unit, sized by `linear_height`, `track_width` and `thumb_size`, thumb in `thumb_color`. Nothing changes in the wrapper's API.
- **Every colour of a measurement wheel picker can be set** (native SDKs). The `wheel` and `dial` styles take `band_color`, `band_text_color` and `row_text_color`, and every style takes `unit_color`, `label_color`, `toggle_active_text_color` and `toggle_text_color`. Nothing changes in the wrapper's API.
- **`app_open` is tracked on a cold launch too** (native SDKs: iOS 1.0.86, Android 1.0.58). It was tracked only
  when the app returned from the background; it is now tracked once each time the app comes to the foreground,
  the launch included. Nothing changes in the wrapper's API.
- **A plan's savings figure is computed from the prices drawn.** `{{savings_percent}}` in a plan's `badge` or `savings_text` is filled by the native SDKs from the prices the paywall shows (the store's once it answers), and the text is hidden when no figure can be worked out.
- **`AppDNA.onboarding.present(null, context: ...)` presents the app's default flow.** The id is nullable, so the default flow can be asked for with an onboarding context. With no context, `AppDNA.presentOnboarding()` takes no argument.
- **Onboarding flows and surveys can be asked for by name.** `AppDNA.presentOnboardingByPlacement(placement)` and `AppDNA.surveys.presentByPlacement(placement)` forward the name to the native SDK. `presentOnboarding()` with no id now presents the app's default flow.
- **A placement can be a name of your own.** `presentPaywallByPlacement` / `presentByPlacement` already take any string; a paywall's placement may now be any name set in the console. Ties between several live paywalls on one placement resolve the same way on every launch, in the native SDKs.
- **An archived, unpublished or deleted flow, paywall or survey stops showing.** After a config fetch, every
  onboarding flow, paywall and survey the server no longer lists is dropped from memory and from the cached
  config, so it does not come back after a restart. An empty list means none are live. A failed fetch
  (offline, an error) removes nothing. Before, a device kept serving every one it had ever fetched.
- Android: **An event upload is one request.** When a reused connection dropped after a batch was sent, OkHttp
  re-sent the batch on its own, outside the queue's retry and backoff, so a batch could reach the server more
  times than the retry policy allows. The upload (in the app and in the background worker) now makes one
  request per attempt and leaves the retry to the queue.
- **Option labels and summary headlines are readable on any step.** An unstyled option label in a Select
  (options without their own fill) and a `summary_screen` headline with no `text_color` take their ink from
  what is behind them; before, labels were dark on a dark step and the headline white on a light one.
- **Unstyled rich text and lists are readable on dark screens.** A `rich_text` or `list` block with no colour
  takes its ink from what is behind it, as text does; before, it was dark on a dark step or fill.
- iOS: **unstyled headings and text inside a dark row or section background are drawn light**, as on Android.
- iOS: **an `animated_loading` block that sets `variant`** draws that variant, as on Android.
- **Text inside a zoned section background is readable.** Unstyled text in a `section_background` takes its ink
  from the zones behind it (one zone: its colour; several: any dark zone means light text). Before, it took the
  step's background, so it could be dark on a dark zone.
- iOS: **the rating block stores its answer** at its `field_id`, as on Android.
- iOS: **Multi-buttons no longer draws a button your data hid**, matching Android.
- **Onboarding image alt text is set in the Console**, in the image block's new "Alt text" field, and read
  out as the image's accessibility label. A blank value is now announced as "Image", as an unset one is
  (it was announced as nothing).
- **Paywall images use their Alt Text as the accessibility label.** The Console's "Alt Text" on an image
  section (`alt`) is now read out by VoiceOver and TalkBack; before, it was saved and ignored.
- **In-app messages honour "Allow Dismiss" and "Dismiss Delay".** With dismissal off, a message draws no
  close button or dismiss text and ignores a tap on its backdrop (and the Android **Back** button); with a delay of N seconds, the close
  button appears after N seconds and the message can't be dismissed before then. The CTA and the secondary
  button keep working, and a message with neither stays dismissable, so the user always has a way out.
  Applies to banner, modal, fullscreen and tooltip messages. Before, the SDK always showed the close button.

- **A select answer drawn in text shows the option's label** (native SDKs). A `{{responses.…}}` or
  `{{onboarding.…}}` token naming a Select, Segmented or chips answer draws the picked label (several, comma-joined),
  also after a relaunch, for a default or host-set answer, and when two steps share a field id. The answer your app
  receives is unchanged: it is still the option's value. Nothing changes in the wrapper's API.
- **Readability and layout fixes in the native renderers** (native SDKs). A paywall's pinned plans sit on the
  paywall's own colour (iOS); a list on its own card spans its row; a summary tile keeps its words whole and a row of
  tiles shares one height; a paywall with no background draws a readable header; unstyled controls, the close control
  and Skip follow the step's background rather than the phone's appearance; Android's status-bar icons follow the
  step's background; the date wheel's rows fade at its edges; a compact date sheet draws in one appearance (iOS); an
  in-app message draws its authored font and sizes (iOS); Android's paywall close circle, plan-card selection circle,
  plan badge and feature-list check colour match iOS. Nothing changes in the wrapper's API.
- **A rule on a number answer matches however the number was written** (native SDKs). A 4-star rating now matches a
  rule written as `4` or `"4"`. Nothing changes in the wrapper's API.
- iOS: **one tap on a button moves a tap-anywhere step once**; it could skip the next step.
- iOS: **a step the user has scrolled stays where they put it**, even when the SDK's own scroll lands late.

### Added

- **`animated_image`: one long image scrolling in a seamless loop** (native SDKs: iOS 1.0.86, Android 1.0.58). Drawn by the native renderers; nothing changes in the wrapper's API.
- **A block's background can reach past it on each side** (native SDKs: iOS 1.0.86, Android 1.0.58). `field_config.background_bleed_top` / `_bottom` / `_left` / `_right` take `"edge"` or a number of points; the native renderers draw it. Nothing changes in the wrapper's API.

## 1.0.23

Wraps iOS 1.0.85 / Android 1.0.57.

### Security

- iOS: the plugin requires Cloud Firestore 12.19.3 or later, with CocoaPods and with Swift Package Manager.
  Firebase reported that Cloud Firestore's Apple SDK compiles in TLS root certificates that trusted intermediate certificate authorities whose private keys were compromised (eMudhra, revoked on 17 October 2026). A network attacker holding such a certificate could impersonate the Firestore servers to an app built with an older Firestore. Firestore 12.19.3 removes them; no 11.x release has the fix. **Rebuild and republish your app** after updating. Android is not affected.

### Fixed

- In-app message buttons open their link on both platforms, including a CTA saved as `{type, value}`
  (the shape the console writes), which before only dismissed the message.

## 1.0.22

Wraps iOS 1.0.84 / Android 1.0.57.

### Installation

- **iOS: Swift Package Manager or CocoaPods.** The plugin supports Flutter's Swift Package Manager
  integration (the default from Flutter 3.44) and installs the AppDNA iOS SDK from its Swift package.
  With CocoaPods, the plugin carries the iOS SDK and compiles it in its own pod, because CocoaPods Trunk
  stops accepting new pods on 2 December 2026. Your `Podfile` names nothing for AppDNA; remove a
  `pod 'AppDNASDK'` line if you added one.
- **Android: push token on first launch** (Android 1.0.57). The token was requested before the SDK's
  own Firebase app existed, so the first launch registered none (or, in an app with its own Firebase, one
  AppDNA cannot send to).

### Dart API

- **`AppDNA.isReady()`**. Answers whether `configure()` has finished. A `present…` call made
  before then now logs that the SDK is not ready yet instead of "Onboarding flow not found".
- **`AppDNALifecycleDelegate.onConfigurationIssue(surface, id, detail)`**: part of a
  published config could not be decoded and was dropped while the rest still renders; `detail`
  carries the field's path and the reason. The SDK also tracks `sdk_decode_dropped`.
- **`AppDNALifecycleDelegate.onEventTracked(name, properties)`**: called for every event the
  SDK tracks, right after it is queued, for forwarding AppDNA analytics into your own pipeline.
- **`LocationData.mapboxId` and `LocationData.placeId`**, set on an answer resolved from a
  tapped Mapbox or Google suggestion.
- **Fixed: `identify` no longer throws on a `LocationData` trait**. It is sent as its answer
  map; any other value the channel cannot carry is dropped with a warning naming its key, and the call
  goes on. Before, the whole `identify` failed.
- **Fixed (Android): a flow the OS ends in the background closes at once**, with a warning,
  instead of after a 15-second wait, and `onboarding_flow_dismissed` is sent. (It is not resumed,
  because `configure` runs from Dart after Android restores the screen.)
- **Android: Play Billing Library 8.** Google Play refuses an app update built on Play Billing
  Library 7, which every app using 1.0.21 or earlier got from the native Android SDK. Android 1.0.56
  builds on Billing 8.0.0, so an app on this version can publish to Play again.

### Paywalls (native)

- **Prices, billing periods and free trials come from the App Store and Google Play**, with the authored values as the fallback; `use_store_price: false` keeps the authored price.
  A free trial is shown only when the user is eligible for it.
- **Fixed (Android): a subscription purchase starts the free trial the paywall shows**.
  Without an `offerToken` the native SDK bought the base plan, so Play charged the full price from day
  one while the paywall said "1 week free trial".
- **A failed purchase leaves the paywall usable on both platforms**: a bottom
  banner (Android drew a full-screen card over the purchase button), whose retry runs the purchase
  again; on iOS a tap on the purchase button while the banner is up now buys.
- **A purchase button on a multi-plan paywall names the plan it will buy**, unless
  `cta.name_plan` is `false`; `cta.plan_format` rewords it.
- **New authoring reaches devices**: sections pinned with `zone: "bottom"`,
  `element_style` on every element, `tab_groups`, countdown variants and
  styling, `sort_order`, a plan's `period`, social-proof caption
  and author.
- **`onPaywallAction` reports `cta_tapped`** (never sent on iOS before), **`plan_changed`,
  `link_tapped`, `custom` and `feature_selected`**.
- **The particle effect fires on its authored trigger**, and after a successful purchase rather than
  on the tap.
- **A paywall's unauthored colours follow the page, not the phone**:
  light paywalls no longer draw blank sections on Android, and iOS no longer changes with the phone's
  appearance.
- **Fixed (Android): an entitlement change is reported on a renewal**, a grace period or a
  billing-retry recovery, not only when the product changes.

### Onboarding (native)

- **A dropdown-style Select can be multi-select**: with `multi_select` the default dropdown is a
  multi-pick menu that stores a list, records each pick for `{{selected.<field_id>.<n>.…}}`, honours
  `max_selections` and closes after each pick. A multi-select field's stored value now draws and records
  the same way on iOS and Android, also when a host writes it mid-step.
- **New step behaviour**: `auto_advance_seconds`, `wait_for_host` and `tap_anywhere_advances`, `skip_to_step`, `dismiss_button_style`, `request_store_review` and the
  `rate_app` button action, and the flow's Celebration Effect.
- **Lottie and Rive render on iOS**, instead of a placeholder box. The iOS SDK now depends on
  `lottie-ios` 4.6+ and `RiveRuntime` 6.x. Rive state-machine inputs apply on both platforms.
- **Sign in with Google draws Google's official mark**; info banners gain an icon,
  colour and link options; form fields honour their authored style,
  `min_length` and `validate_format`; `bubble_scroll` category rows and same-step visibility
  conditions; a media gallery title.
- **Unstyled text and controls follow the step's background**: light on a dark,
  gradient or image step, unchanged on a light one.
- **Location fields resolve a tapped suggestion** and support Google as a provider, with Google's
  attribution drawn for you. Location settings now reach the Location content block on
  both platforms.
- **Fixed: a button with an unrecognised action keeps the step's answers**; a question step
  the user comes back to shows their choice; a dropdown select opens its option sheet;
 `{{onboarding.<step>.<field>.city}}` resolves; a circular countdown's ring moves.
- **Fixed (Android):** a block-based step no longer draws a Skip over a bottom-zone Continue;
  typed text and an interactive chat step survive a rotation; a nested answer reads
  back the same after a relaunch; a map pans with a drag and no longer stalls the app when
  its step opens; an empty `layout.content_blocks` falls back to the step's blocks;
 the location field counts characters as a user sees them and its Search key closes
  the keyboard.
- **Fixed (Android): rich text draws as on iOS**: CommonMark emphasis, strikethrough, code spans and
  escapes, HTML entities (`&amp;` as `&`), and a link to an international host
  opens the same domain as on iOS.

### Surveys, push, targeting and events (native)

- **Store reviews are never pre-screened by a survey's answers**; `review_prompt_accepted` /
  `review_prompt_declined` are no longer sent.
- **Fixed: emoji answers are scored against the question's own scale**; the feedback
  form appears after a negative answer and records how it ended; likert
  questions render on iOS; `neq` / `in` / `not_in` trigger conditions work and an unknown
  `frequency` means `once`.
- **iOS reports `push_dismissed`** for every AppDNA push.
- **Targeting**: a trait counts as present only when non-null; an operator the SDK does not
  implement matches nobody instead of everyone, and `not_exists` works.
- **Fixed: a null trait is kept** and `{{user.x | fallback}}` takes the fallback for it; a deferred deep link survives a launch with no network; one wrongly-typed field no
  longer drops a whole iOS flow, paywall or survey; compressed responses are read on Android.
- **`store_listing_opened` carries `store`** on both platforms.

## 1.0.21

Wraps iOS 1.0.83 / Android 1.0.55.

- **`AppDNA.reportPayingUser({productId, priceCents, currency})`** — tell AppDNA that the current
  user is in a paid state for a subscription the SDK never sold (billing run by your own server, a
  web checkout, a seat sold by a salesperson). Emits `paying_user_reported` with `source: "host"`.
  Every argument is optional; the price is analytics only, because the paying-user meter counts
  distinct users rather than money. Safe to call on every launch — repeating it in a month costs
  nothing and misses nothing. Call `identify()` first: the SDK attaches the identity it already
  holds, and there is deliberately no user-id argument, so an app can only report its own users.
- **Fixed: `setInitDelegate` could lose a real degradation (both platforms).** When the SDK already had a
  pending init error and your Dart code started listening, the bridge swallowed one `onInitDegraded` so the
  pending error was not delivered twice — but it swallowed whichever arrived FIRST. A degradation raised
  just after you started listening was dropped, and the older, stale error was delivered in its place. The
  duplicate is now identified by its type and message, so only the actual repeat is dropped.

## 1.0.20

- **`flushInterval`, `batchSize` and `configTTL` reach the native SDK only when you set them.** The plugin
  used to fill in 30 / 20 / 3600 when they were omitted, so native treated every Flutter app as having set
  them. Native now resolves each one as: your option > the value the server returns with the bootstrap
  request (if positive) > its default (30 s, no cap, 3600 s). `batchSize` now works on both platforms: it caps
  the network-sized batch (100 / 50 / 20) — the flush threshold and the most one upload sends; a value below 1 is
  ignored (logged), as if not set.
- **Experiments: Traffic Allocation and targeting are applied (native SDKs).** `getVariant` returns `null`,
  `isInVariant` `false`, and no exposure is recorded for a user outside the experiment's traffic allocation
  or targeting rules (countries, minimum app version, new users only, user trait conditions); servable
  surfaces show the live entity to them. Before, every user on a targeted platform got a variant.
- **`shutdown()` uploads the queued events.** On both platforms it now makes one last attempt to upload
  the queued events; whatever it cannot send stays on the device and is sent after the next `configure()`
  (Android also hands it to a background upload once the attempt has finished). Before, on iOS the attempt
  could be dropped before it ran, and Android only scheduled the background upload — which, when it ran
  during another upload, ended without sending anything. After `shutdown()` and a new `configure()`, events
  the old session's last upload delivered are not sent again (both platforms).
- **A large queue of unsent events no longer slows uploads or `configure()`.** With up to 10,000 events
  queued, each upload used to read the whole queue (twice on iOS) and `configure()` after `shutdown()` waited
  for it; now an upload reads only the events it sends, on both platforms.
- **A failed bootstrap no longer lasts the whole session (native SDKs).** When the bootstrap fails (for
  example, the app starts offline) the SDK becomes ready on cached config, reports the failure through
  `onInitDegraded` (the native Android SDK now reports it as iOS does), and retries the bootstrap when the
  network comes back, on foreground — every trigger (foreground or network regained) waits a random 0–1 s —
  and after a backoff of up to 5 minutes (at most 10 retries). A 401 or 403
  (the server refused the API key) ends the retries; a 429's `Retry-After` holds the next one back. A retry
  that succeeds fetches remote config and starts the Firestore listeners; `onReady` does not fire again.
- ⚠️ **If you already pass `batchSize`, it is now a hard cap.** It had no effect before this release; with
  `batchSize: 10`, every upload now sends at most 10 events. Remove it, or raise it, unless that is what you
  want. Passing an option's default (`flushInterval` 30, `batchSize` 100, `configTTL` 3600) is the same as not
  passing it, on both platforms.
- **`onInitDegraded` reaches every listening engine.** With several Flutter engines, only the last one to call
  `setInitDelegate` received it, and any engine's cancel stopped it for all; one native delegate now fans out to
  every listener, and a listener that joins late is replayed the pending degradation. On iOS the error `type` now
  matches Android (`BootstrapFailed`, `SubsystemFailed`, `FirebaseConfigMissing`; `UnsupportedBlockType` on iOS
  only) instead of `AppDNAInitError`.
- **Event queue (native SDKs).** iOS: a launch that cannot read the queue file yet (a background launch before
  the first unlock) leaves it as it is — it used to index it as empty, and the next flush could truncate the
  unread events, uncounted; an older SDK's queue file is migrated in one atomic write; a failed compaction
  counts nothing, a successful one counts its drops once; a file that cannot be opened for appending is never
  overwritten. Both: the 5 MB quota measures the queued events' bytes the same way and evicts the oldest 10 %
  until they fit; the in-app queue reloads its window once it drains, so a backlog over 1,000 events is sent (and
  removes stored events another upload already delivered, which could stop the reload); the OS background upload
  drops and counts a permanently rejected batch and ends its run, the next run sending the rest (iOS kept sending
  it, blocking every later run; Android went on with up to 50 more batches); a 401 / 403 (invalid or revoked API
  key) pauses uploads at once — in-app and background — until the next foreground or `AppDNA.flush()` (the in-app
  queue paused only after 5 failed cycles, dropping a batch on each). iOS: an event queued while an older SDK's
  queue file could not be migrated yet starts its own line (it joined the file's last line, and the next read lost
  every event in it); the 10,000-event limit holds after every event queued (it was applied every 500), and the
  background upload sends up to 50 batches per run (it sent one), as on Android. Android: the event database upgrades in one chunked pass, tolerates two upgrades or two
  creations at once, and a later downgrade to 1.0.54 or newer (a downgrade to 1.0.53 or older cannot open the database); queuing an event no longer reads the whole table (running totals); an
  eviction is counted once, after it commits.
- **Do not roll back to plugin 1.0.19 or earlier after shipping this version (Android).** Its native Android SDK
  writes event database schema version 4, which Android SDK 1.0.53 and earlier (plugin 1.0.19 and earlier) cannot
  open: after such a rollback no event is recorded or sent until the app updates again to plugin 1.0.20 or later
  (or is reinstalled, or its data is cleared).
- **Offline cold start (Android) and cached surveys (both).** On Android, paywalls, onboarding flows, surveys,
  in-app messages and experiments cached by a previous session load again on an offline cold start (each cache
  was skipped); on both platforms cached surveys reach the survey manager at start-up.
- **Experiment targeting answers identically on both platforms (native SDKs).** "New users only" treats a
  reinstall, or a restore from a backup or device transfer, as a new install on both (iOS no longer reads a
  backed-up install date — see below); the device country is the first two-letter country code among the
  locale's and the preferred languages' regions (Android no longer reads the SIM's or the network's country, which
  iOS has no equivalent of); a malformed `traffic_allocation` allocates no one and a malformed `started_at_ms` no
  longer drops the experiment (iOS); a `started_at_ms` outside the 64-bit range is absent (Android saturated it);
  a malformed entry of `variants` is dropped on its own (iOS dropped every variant, Android kept it with a
  placeholder id or weight 0); a true/false trait is
  never a number, and integer traits of every width compare as numbers; a trait condition without a readable
  trait or operator excludes the user.
- **"New users only": the install date on iOS.** The SDK's own install marker, in its backup-excluded directory,
  written by the first `configure()` of an install: an app update keeps it; a reinstall, or a restore from a
  backup or device transfer, starts a new one (the restored Documents directory date and preferences are not
  read). The first launch with this version on an install where an older AppDNA SDK already ran takes the app
  container's creation date once. An app that adds the AppDNA SDK in an update dates its existing users from that
  update on iOS (Android: `PackageInfo.firstInstallTime`, the original install).
- **Location traits on iOS.** The `country`, `region`, `city` and `timezone` traits from the IP address stay
  through `identify(userId, traits)`, a change of user and `reset()` (your own trait of the same name wins).
- **Error `type` in a minified Android build.** `onInitDegraded` and `getLastInitError` report an explicit type per
  init error (`BootstrapFailed`, …) rather than the class's runtime name, and the native SDK's rules keep the names
  of its exception classes.
- **Bootstrap retries (native SDKs).** A 429 at `configure()` holds the first retry back for its `Retry-After`;
  a trigger during a retry in flight no longer starts the next one at once.
- **Network state (native SDKs).** iOS: the network monitor's state is thread-safe. Android: losing Wi-Fi
  while cellular is up no longer reads as offline; a VPN counts as connected on every path; only the default
  network sets the connection type (a change on a background network did).
- **`setInitDelegate` works on iOS.** The iOS plugin registered the init event channel with a handler that
  never emitted, so `onInitDegraded` reached Flutter apps on Android only. It now forwards the native iOS
  delegate, with the same `{message, type}` map as Android. `lastInitError()` answers on both platforms.
- **A push tap after `shutdown()` is no longer lost (Android).** A drain of waiting taps posted while the SDK
  was ready could run after `shutdown()` and hand a tap to the shut-down SDK, which dropped it. Now it hands
  nothing over and waits for the next `configure()`.
- **Event uploads during an outage (Android).** After 5 consecutive upload failures the queue pauses; every
  `track()` that filled a batch used to clear the pause and start a full upload cycle. Now only the app
  coming to the foreground and `AppDNA.flush()` clear it, as on iOS. On both platforms the pause now also
  holds for the OS background upload (WorkManager / BGProcessingTask): backgrounding a paused app schedules
  none, and one that runs while paused uploads nothing.
- **The iOS bootstrap is never answered from the HTTP cache.** It was cached for 24 hours, so a later
  launch could start from a day-old answer — a runtime lock, a new map key or the device's location took up
  to a day to arrive. Every bootstrap now reaches the server; with no network it fails (the SDK runs on its
  cached configuration), as on Android.
- **`shutdown()` during start-up.** A native bootstrap that answers after `AppDNA.shutdown()`, or after a
  newer `configure()`, is now ignored on both platforms. Before, it could make a shut-down SDK ready again
  (firing `onReady`), and on Android leave it refusing every later `configure()`; after `shutdown()` and a
  new `configure()`, it could make the SDK ready before the new configure's bootstrap answered.
- **Push action buttons and custom sound from the Console.** They are displayed by the native SDKs; see the
  iOS and Android push guides. A button tap reaches `onPushTapped(notification, actionId)` with the button's
  id, and a text-reply button's text arrives in `notification['data']['reply_text']`.
- **iOS billing (native SDK).** `AppDNABillingDelegate.onEntitlementsChanged` now fires on iOS too, with the
  `onEntitlementsChanged` stream, including on renewal, expiry and refund, and only on a real change;
  `expiresAt` is the real expiry (StoreKit's, or the server's for a cross-platform entry) and `status` is `active` / `expired` from the real `isActive` (a billing
  grace period or billing retry stays `active`). iOS purchases are verified by the AppDNA server in the background
  under `storeKit2`, and `transaction.environment` reports `production` / `sandbox` / `xcode` on iOS.
- **iOS sign-out reports entitlements.** `AppDNA.reset()` now also fires `onEntitlementsChanged` (delegate
  and stream) when the set changes: it reports the device's StoreKit entitlements, which belong to the Apple
  ID, without the signed-out user's entitlements from other platforms — not an empty list, and nothing when
  that is already the last-reported state. This applies under `storeKit2` and under RevenueCat or Adapty:
  the published plugin links neither provider SDK, so the iOS SDK reads StoreKit itself. Only RevenueCat or
  Adapty linked into a source build of the iOS SDK skips the check. With no billing provider, nothing fires.
- **Interactive maps with no host code.** A map block with interactivity on now pans and zooms from
  the bundled native map — before, without `registerMapView` it silently drew a still image. Mapbox /
  Google provider choice, fullscreen and top/bottom placement, editable theme colours. Existing flows with
  interactivity on become interactive on upgrade without being republished.
- **Host data reaches every onboarding field.** `onBeforeStepRender`'s `dataContext` now resolves in
  every text and image field, and a Select can build its options — including the stored value — from a host
  list. Unresolved `{{…}}` text renders empty instead of the literal token.
- **Device time zone on every event.** Events now carry `device.timezone`, the device's IANA zone id,
  read by the wrapped native SDK on each event (nothing to change in Dart). The AppDNA server keeps the
  latest one on the identified user's profile, so pushes sent in the user's time zone, push quiet hours
  and journey waits use it without a `timezone` trait; a trait passed to `identify` still takes precedence.
- **Config and feature-flag callbacks fire together.** `AppDNA.remoteConfig.onChanged` and
  `AppDNA.features.onChanged` both fire on every config refresh the SDK applies, whether or not the values
  that callback is about changed: both natives signal one `configUpdated` for the whole config document.
  Compare the values you read if you only want to act on a real change.
- **iOS purchase result.** `AppDNA.billing.purchase()` returns the product's entitlement with its real
  `expiresAt` and `status` (read after the purchase); it was a placeholder with `expiresAt: null`.
- **iOS billing fixes in the wrapped SDK.** A subscription in its billing grace period, or a server
  entitlement in `grace_period` / `billing_retry`, is reported active although its `expiresAt` has passed;
  with RevenueCat linked into AppDNA (source builds), a purchase the user cancels returns
  `{status: "cancelled"}` (it was a `PURCHASE_ERROR`).
- **Push.** A **Dismiss** button never opens the app (iOS); a text-reply button's typed text reaches
  `onPushTapped` on Android 7–11. Android: a push tap that was waiting for `configure()` when you called
  `shutdown()` is dropped, as on iOS; it used to be delivered to the next `configure()`, possibly for
  another user.
- **iOS entitlement checks on a slow network.** A server reply that arrives as the 2.5-second wait runs
  out is no longer reported twice, and while one reply is outstanding later checks for the same user wait
  on it instead of each sending another request. **Android countdown:** a `target_datetime` more than about
  68 years away counts the real time, as on iOS (it was capped at 24855 days). On iOS, the Notification Service Extension links the new
  `AppDNANotificationExtension` pod (see the iOS push guide).
- **`diagnose()`** reports `vetoTimeout` as given (`0.5`, not `1` on Android or `0` on iOS).
- **Push payload types.** The `notification` map an `AppDNAPushDelegate` receives has real Dart types:
  `notification['actions'] as List<Map<String, dynamic>>?` no longer throws, and `actions` is absent (not an
  empty list) when the push has no buttons, as on React Native.
- **"Show more".** A button with action "Refresh this step" calls `onElementInteraction` with
  action `refresh`; return `{'dataContext': {...}}` to replace keys of the step's `hook_data` (`null` removes a
  key). A `refresh` reply now gets **8 seconds** — the bridge waits that long even when
  `vetoTimeout` is shorter, and the SDK drops a later reply even when it is larger (other interactions
  keep `vetoTimeout`, default 5 s) — and `dataContext` crosses the bridge with its `null` members intact.

- 🔴 **Four presentation calls stopped throwing the native answer away.** `AppDNA.presentOnboarding`,
  `AppDNA.onboarding.present`, `AppDNA.screen.show` and `AppDNA.screen.showFlow` returned
  `Future<void>`, so `await AppDNA.presentOnboarding('typo_id')` completed **successfully** with no
  onboarding on screen and a host could not tell that from a flow that ran. All four now return
  `Future<bool>` — `false` when the id is not in the published config, when the SDK is not configured
  yet, or when there was no view controller / foreground Activity to present from. Both natives
  always returned this value and React Native always delivered it; Flutter was the only surface that
  did not. This fix is in the Flutter plugin only (the Dart facade and its Kotlin / Swift bridge); it
  needed no change to the wrapped native SDKs (the billing, push and onboarding items below do change
  the wrapped iOS 1.0.82 / Android 1.0.54).
- **Source-compatible.** Existing code that awaits and ignores the result keeps compiling; only the
  declared type widened.
- 🔴 **The plugin's iOS side now COMPILES.** `ElementInteractionResult(...)` was called with its
  arguments out of declaration order, which Swift rejects — so since 1.0.17 a Flutter host building
  for iOS failed with *"Argument 'fieldConfigPatches' must precede argument 'fieldOptions'"*. Nothing
  caught it because nothing compiled this file: `flutter analyze`/`flutter test` are Dart and CI
  compiled only the Android half. CI now compiles the iOS half too.

### Billing ownership, sign-in timeout, push forwarding, consumables, location

Needs the AppDNA server from the same release. Wraps iOS 1.0.82 / Android 1.0.54.

**Billing ownership (both platforms)**
- `billingProvider` now decides who owns a store transaction. Only `storeKit2` (the default) lets
  the SDK buy through the store itself and finish (iOS) or verify + acknowledge (Android). Under `revenueCat`, `adapty` or
  `none` the SDK never finishes, acknowledges or consumes a transaction; before, a `revenueCat` host
  on iOS had every StoreKit update finished by the SDK, and on Android its paywall bought through
  Play.
- A paywall tap under `revenueCat` (not linked into the native SDK — every published channel),
  `adapty` (Android, and iOS unlinked) or `none` fails loudly: one `purchase_failed`
  (`error_type: providerNotAvailable`), then `onPaywallPurchaseFailed` with `errorType:
  'providerNotAvailable'` and the tapped plan's `productId`, then the paywall's failure route. No
  `onPaywallPurchaseStarted`. On iOS a tap under `none` used to do nothing at all. Start the
  purchase with your provider from that callback.
- **`onPaywallPurchaseFailed` now receives the real `errorType` and `productId`** (it received
  `'unknown'` / `null` on both platforms, whatever the failure). A failed `billing.purchase` keeps
  its `PURCHASE_ERROR` code and now carries `details['errorType']`
  (`(e as PlatformException).details?['errorType']`).
- **Restore can fail.** `billing.restorePurchases()` throws `PlatformException('RESTORE_ERROR')`
  with `details['errorType']` (`details` was `null` on both platforms): `providerNotAvailable` under
  `revenueCat` / `adapty` / `none` (restore through your provider — on iOS an unlinked `revenueCat`
  used to run a StoreKit restore, and an unlinked `adapty` returned `[]` and fired
  `onRestoreCompleted([])`; on Android it returned `[]` under `none`, and under `revenueCat` / `adapty` ran
  AppDNA's own Play restore and returned the cached entitlements); on Android `storeKit2`, `networkError` /
  `serverError`. Entitlements stay unchanged.
- Under `revenueCat` the device no longer emits `subscription_renewed` / `subscription_canceled` /
  `subscription_renewal_failed`; the RevenueCat webhook is the single source. `adapty` keeps them.
- **iOS: an `adapty` provider with an empty key** (`AppDNABillingProvider.adapty('')`) is refused,
  logged as a warning, and falls back to the default `storeKit2`. It used to configure Adapty with an
  empty key. Android already fell back to `storeKit2`, silently; it now logs the refusal too.
- `purchase` / `restorePurchases` called before `configure` completes fail with "AppDNA SDK not
  configured yet — call configure() first" (`errorType` `unknown`); on Android a paywall tap made
  after `configure` but before billing has initialised reports the same (not `providerNotAvailable`).
  A paywall restore tap before billing is ready, or after `shutdown()`, reports the same `unknown`
  error on both platforms, without `onPaywallRestoreStarted` (on Android `onPaywallRestoreStarted` used
  to fire first, then a "Billing bridge not configured" failure with no error type). On Android a paywall restore tap under `revenueCat` / `adapty` / `none` is now refused with
  `providerNotAvailable`, without `onPaywallRestoreStarted` (iOS never fired it); before, Started fired,
  then `revenueCat` / `adapty` ran a Play restore through AppDNA and `none` failed with "Billing bridge
  not configured" and no error type.
  `shutdown()` during a paywall purchase or restore no longer reports it as failed.
- Android purchase errors: re-buying an owned item can fail — with a message ending in `item_already_owned`
  (error type `unknown`) when an owned consumable cannot be consumed and bought again in the same tap, and with
  `verificationFailed` when the owned purchase's verification fails. `productNotFound` now reaches
  you as the purchase error type, and verification failures report `verificationFailed` (was
  `unknown`) — `networkError` when the verify does not answer within 30 s. A purchase started while the Play connection is failing fails within 30 s with
  `serverError`.
- A refused purchase or restore under `revenueCat` / `adapty` carries one message on both platforms
  and on every path (direct call and paywall tap): "RevenueCat: purchases are made by RevenueCat in
  your app" ("Adapty: …" for Adapty).
- The paywall's purchase button no longer stays disabled with its spinner: it is enabled again after
  every failed, cancelled or pending purchase (both platforms), after a successful purchase when it
  has no `on_success` action or one this SDK version does not know (the paywall stays up for your
  app to close), and on Android when `shutdown()` cancels the purchase.
- **Android `storeKit2` purchases are now verified and acknowledged.** The SDK's `/billing/verify`
  call was refused by the server, so a Play purchase was never acknowledged and Play refunded it after
  3 days. It is now verified and acknowledged (or consumed).
- iOS event parity: the paywall `purchase_restore_failed` carries `error_type`; a paywall restore with
  no billing bridge emits `purchase_restore_failed{error_type: providerNotAvailable}`; a direct
  `billing.purchase` emits `purchase_started` / `purchase_failed`, as on Android; a failed direct
  `restorePurchases()` tracks `purchase_restore_failed` (no `paywall_id`).
- Native API note (Android): source-compatible; binary-incompatible only for precompiled callers of
  `PurchaseResult.Failed.copy` (it gained `errorType`).
- The SDK sends `billing_owner` on its Android verify / restore calls; an app with a connected
  RevenueCat or Adapty integration that still runs an older Android SDK on `storeKit2` gets its
  verifications refused until it updates.

**Late purchases and consumables (no Dart API change)**
- `onPurchaseCompleted` may arrive later, through a delivery queue: on Android for a purchase whose
  verification failed or that was made outside the app — e.g. a resubscribe from the Play Store, a
  promo-code redemption, a PENDING purchase that completed while the app was killed, or a plan change
  (reported once at the next return to the foreground — app start included — `identify`, restore or
  `refreshEntitlementCache()`, as `purchase_completed` + `subscription_started` for a subscription,
  with an empty `paywall_id`); on iOS for interrupted and Ask-to-Buy purchases.
  The queue also holds an iOS Ask-to-Buy approval that arrives with no `purchase()` call waiting for
  it, and a purchase reported after its `purchase()` call was cancelled (e.g. the paywall closed). On iOS a re-buy of an owned item
  fires no `onPurchaseCompleted` (`billing.purchase()` still returns `status: 'purchased'`). The queue is
  drained when your billing listener is attached, and then, while one is attached, whenever the SDK
  reports a purchase, after `identify` and at app start; on Android also on each return to the
  foreground, after a restore and after `refreshEntitlementCache()`. **Any Flutter
  billing listener drains it** (the plugin cannot see whether you override `onPurchaseCompleted`), so
  implement `onPurchaseCompleted` and grant idempotently by `transactionId` — delivery is at least
  once. The queue keeps 100 entries for 30 days; past either, a purchase needs a manual grant.
- Known: after a reinstall, a purchase acknowledged before it is not reported again; a late-reported
  Android plan change looks like a new subscription.
- Android consumables are consumed immediately, so they can be bought again at once;
  the `transaction` map passed to `onPurchaseCompleted` has no quantity.
- Re-buying an owned item emits `purchase_restored` (`reason: "item_already_owned"`, no price)
  instead of a second `purchase_completed`; restore emits no `purchase_restored` for a purchase it
  just reported. On Android an `ITEM_ALREADY_OWNED` returned synchronously by Play is handled like
  the listener result (it was `launch_billing_flow_failed`).
- On `storeKit2`, a trial purchase reports `is_trial: true` and price 0, and iOS purchases report
  the charged price (RevenueCat / Adapty omit `is_trial`). A late iOS purchase made while another
  user was signed in is delivered when that user signs in; the SDK keeps one device-wide owner map
  for purchase tokens.
- Android: `TransactionInfo.transactionId` falls back to the purchase token (not the product id)
  when Play gives no order id; a user id that is not a canonical 8-4-4-4-12 UUID (e.g. `1-2-3-4-5`)
  is now hashed into the `appAccountToken`, as on iOS; a lifetime purchase no longer disappears after
  an entitlement update (older cached entries without a type are read as lifetime when they are
  active Play entries without an expiry); server-side refunds and renewals now reach the device;
  `reset()` and `identify` with a different user clear the cached entitlements
  (the first `identify` after an anonymous session keeps them).
- Android now also detects a renewal by the Play order id's `..N` suffix, so new
  `subscription_renewed` events appear, including on a trial conversion. Known: a same-product
  base-plan change counts as a renewal, and a 7-day trial conversion found this way is timed when the
  device notices it — mostly in the d30 trial-to-paid window rather than d7.
- New event properties: `emitted_by`, lifecycle `transaction_id` / `original_transaction_id` /
  `cancel_semantics`, `original_transaction_id` on `purchase_completed` and `subscription_started`,
  `is_consumable`; `delivery_id` on `push_delivered` / `push_tapped`; `purchase_failed.reason` now
  carries the server's code for a verification failure. `AppDNA.track` drops a host-passed
  `emitted_by` / `_appdna_origin`, also on calls made before `configure`.

**Streams after `shutdown()` → `configure()`**
- **`billing.onEntitlementsChanged` and the web-entitlement stream keep emitting after
  `AppDNA.shutdown()` then `AppDNA.configure()`** (both platforms). They went silent for the rest of
  the process: the native `shutdown()` drops every entitlement listener and the plugin never registered
  again. Each change is still emitted once. A web-entitlement listen made before `configure()` is now
  attached by `configure()` on Android (it was dropped).
- Android: the remote-config and feature-flag change streams now fire on every config refresh,
  including after `shutdown()` → `configure()` and when listened to before the SDK is ready (they could
  stay silent for the whole session).
- Android: the in-app message stream's delegate and `shouldShowMessage` veto are applied again by
  every `configure()`, so they keep working after `shutdown()` → `configure()` and when listened to
  before `configure()` (they were set on the native message manager of that moment only).
- iOS: `billing.purchase()` returns `{status: 'cancelled'}` only for a real user cancellation (typed
  error), no longer for any error whose message contains "cancel"; other failures throw
  `PURCHASE_ERROR` with their `errorType`.

**Onboarding**
- **`vetoTimeout` is honoured on every Flutter hook** (it was ignored — 5 s everywhere), and
  `diagnose()` reports the real number of timed-out hooks. A value ≤ 0 means the default (5 s).
- **Sign-in actions in `onBeforeStepAdvance` wait at least 120 s** (`max(vetoTimeout, 120 s)`), so a
  Google / Apple sign-in with an account picker or 2FA no longer ends in "Sign-in isn't available
  right now" after 5 s. Make the sign-in hook idempotent: a reply after 120 s is dropped and the
  user retries.
- iOS: an `onBeforeStepAdvance` answer of `{'type': 'skipToWithData', 'stepId': …}` now skips to
  `stepId`, as on Android; it advanced to the next step instead. `{'type': 'skipTo', 'stepId': …,
  'data': {…}}` remains the canonical form.
- The SDK's own interactive map (new in this release — see the interactive-maps entry above) draws the route polyline, otherwise
  straight segments between the stops. With auto-fit on (the default) the camera fits the route and its
  stops, and a single point uses zoom 15; with auto-fit off it centres on the authored centre at the
  authored zoom.
- **`AppDNA.deepLinks.getLocationData` no longer crashes on iOS** after a typed answer, and returns
  `formattedAddress` / `rawQuery` with null coordinates for text typed without selecting a
  suggestion (Android returned `null`); a selection carries city, state, country, coordinates and
  timezone. Both location writers on both platforms (the form-step Location field and the Location
  content block) now store the same shape: the iOS form-step field stores typed text (it stored
  nothing), a blank value is left out rather than stored as `''`, a failed time-zone lookup (on
  device or AppDNA's) stores no zone instead of `'UTC'`, and a selection stores `timezoneOffset` and
  `rawQuery` (the typed search text).
- An `onBeforeStepAdvance` reply `{'type': 'skipTo'}` (or `skipToWithData`) without a `stepId`, or with
  a blank one, is no longer a skip: on a sign-in step the bridge blocks it as no answer (it advanced the
  user past the sign-in step), elsewhere it proceeds (with its `data`, if any).
- iOS: a `social_login` tap on a step with an input field whose id is `action` or `provider` now still
  reports `action: 'social_login'` and the button's provider (as Android does).
- `AppDNA.setSessionData` with a value that is not valid JSON (for example `double.nan`) no longer
  throws on Android; on both platforms that value is not saved to disk and a warning naming it is
  logged. Every other saved value is kept.
- 🔴 **Dart source break:** `LocationData`'s fields other than `formattedAddress` are now nullable
  (`city`, `state`, `stateCode`, `country`, `countryCode`, `latitude`, `longitude`, `timezone`,
  `timezoneOffset`, `rawQuery`), and `LocationData.fromMap` no longer invents `''` / `0.0` /
  `'UTC'` / `0` for a missing value. Code that reads them as non-null must handle `null`.
- Android: location autocomplete no longer stores `0,0` for a suggestion that comes back without
  coordinates (the suggestion is kept, without `latitude` / `longitude`); the event
  queue no longer spins the IO thread pool when `flushInterval` is very large.

**Push**
- Android: the SDK's messaging service handles only AppDNA-marked pushes (`appdna: "1"`);
  `onPushReceived` no longer fires for your own messages, and a data-only message is never shown as a
  blank notification. Turn the service off with the resource bool
  `appdna_messaging_service_enabled` = `false`.
- **Tap routing follows one ladder on both platforms:** the tapped button, then the push's `action`,
  then flat `action_type` / `action_value`, then `screen_id`, then `deep_link` — a push with both an
  action and a `screen_id` now follows the action (Android used to prefer `screen_id`). iOS
  additionally falls back to the first button's action when the push has none of these.
- `AppDNAPush.handlePushTap()` (Android) returns `false` and does nothing for an intent without the
  AppDNA marker — except a tap on a notification that an Android SDK before 1.0.54 displayed (still in
  the tray when the app updates), which predates the marker: an intent whose extras are exactly that
  SDK's tap keys is still handled as an AppDNA tap.
- Android: a tap on a notification that reaches the running app through `onNewIntent` (body, button
  and text-reply taps on notifications the SDK displayed, and a tap that restores the app after its
  process was killed) is tracked, routed and passed to `onPushTapped` by the plugin itself, once the SDK
  is configured. Before, the plugin read only the activity's launch intent, so these taps did nothing.
  `handlePushTap()` now answers for the newest intent (the last one through `onNewIntent`, else the
  launch intent) — only that one, so an older launch tap no longer answers `true` for a newer intent
  that is not a tap; it returns `true` for a tap the plugin already handled, without tracking or routing
  it again. It answers at once: before `configure`, after `shutdown()` or after a `configure` that
  threw, it used to wait for the SDK (for ever, if it never became ready); a tap not handled yet is now
  tracked and routed once the SDK is ready (one asked for before `configure` used to be lost).
- Android: a tap that starts a new activity while the Flutter engine is still running (a cached engine,
  or the activity was closed with Back) is handed to the SDK when the plugin attaches to that activity.
  It was handled only if the app called `configure` again or `handlePushTap()`.
- Android: before `configure`, intents that are not AppDNA taps are no longer held for the SDK, and the taps
  that wait for it are held once for the whole app (at most 64). `handlePushTap()` answers `false` for such an
  intent at once, and keeps answering `true` for a tap even if the native SDK fails while handling it.
- Android: a push delegate set before `configure` now receives `onPushReceived` / `onPushTapped`; it
  was dropped by the native SDK.
- Android 8.0 / 8.1: a push with a channel group no longer crashes the app (the native SDK called an
  API 28 method there). Dismissing a presentation with another queued behind it no longer crashes
  below Android 15.
- Android: a push action (tapped button or body action) with a blank value routes nowhere instead of
  falling through to `screen_id` / `deep_link`.
- New `AppDNA.push.isAppDNAMessage(data)`, `handleMessage(data)` and `handleTap(data, actionId:)`
  for apps that own Firebase Messaging (`firebase_messaging`). Each is a no-op returning `false` for
  a push without the marker, and tracks each push once even if the SDK also saw it.
  `handleMessage` tracks delivery and never displays anything.
- **iOS: the SDK installs its notification handler at launch**, chaining any existing
  `UNUserNotificationCenter` delegate (including `FlutterAppDelegate` / FlutterFire), so AppDNA pushes
  are tracked and routed — cold-start taps included — with no forwarding code. Info.plist keys:
  `AppDNADisableNotificationProxy` (opt out) and `AppDNAForegroundPresentation`. With FlutterFire as
  the outer notification delegate, a push arriving in the **foreground** keeps FlutterFire's
  presentation and is not tracked as delivered unless `AppDNAForegroundPresentation` is set or the
  delegate AppDNA wrapped implements `willPresent`; taps are still tracked, because FlutterFire forwards
  them to the delegate it wrapped. With **no** notification delegate and no push library, an AppDNA push arriving in
  the foreground is now shown (AppDNA's foreground options), tracked as delivered and passed to
  `onPushReceived` — before, it was not shown. When the SDK ends up as the OUTER delegate and your
  delegate implements `willPresent` (or `AppDNAForegroundPresentation` is set), AppDNA's foreground
  options apply to AppDNA pushes and your delegate is not called for them; if neither holds, iOS does
  not ask, and an AppDNA push arriving in the foreground is not shown and not tracked as delivered. Other pushes
  are forwarded to your delegate when it implements the method (otherwise completed with no
  presentation, the iOS default); the exception is the `AppDNAForegroundPresentation` trade-off (with
  the key set, and AppDNA innermost under FlutterFire with no delegate of its own to forward to, your
  own FCM pushes get no foreground presentation).
- **Android: the tap that launched the app is handled at `configure`.** The plugin hands the launch intent
  to the native SDK when you call `configure`, as the React Native module does, so the tap is tracked,
  routed and passed to `onPushTapped` without a call to `AppDNAPush.handlePushTap()`. Calling it as well is
  safe: it returns `true` for a tap already handled and tracks and routes nothing again. The plugin hands
  native a copy of each tap intent — from `configure`, from `onNewIntent` and from `handlePushTap()` — so
  the activity's intent keeps its `appdna`, `push_id` and `delivery_id` extras, as on React Native. It
  hands each intent over once: calling `configure` again (after `shutdown()`) does not re-run the launch
  intent, however many taps came after it, and a tap on a notification an earlier SDK version posted is
  routed once.

**Build**
- The plugin ships a `consumer-rules.pro`, so an R8-minified Android release build keeps the classes
  the plugin needs.
- iOS: the SDK no longer references the Contacts, EventKit, App Tracking Transparency or
  Photos-library APIs unless your flow uses those permission steps. Every app still needs
  `NSLocationWhenInUseUsageDescription`. If App Store Connect still asks for a key, add it and tell us.

## 1.0.17

- Wraps iOS 1.0.79 / Android 1.0.51. **No Dart API change** — every fix and addition below is in the
  wrapped native SDKs, so upgrading is a version bump only.
- Onboarding fixes: the stray grey "Skip" no longer draws on every Android screen; `horizontal_align`
  is honoured on a width-constrained block (a 75%-wide sound button or button authored `center`
  was stuck left); content pinned behind the bottom button zone is reachable again, because the
  scroll reserve is measured instead of a hardcoded 80dp; a summary card with one unresolved token
  keeps the card instead of disappearing; the "or" between the social-login divider segments takes
  the authored colour.
- Onboarding additions: a **Multi-buttons** group that lays 1–3 real buttons per row with a centred
  or stretched last row and its own background; and a button action that **refreshes a step in place**,
  letting the host swap a select's options without advancing the flow.
- Paywalls: a standalone **Back button** (style, position, colour, size, delay, text) independent of
  the close affordance, plus a Restore background colour and corner radius and a corner radius on
  each extra CTA button.

## 1.0.16

- Wraps iOS 1.0.78 / Android 1.0.50. **No Dart API change** — every fix and addition below is in the
  wrapped native SDKs, so upgrading is a version bump only.
- Onboarding: a CTA with `action: "skip"` now advances on Android (it was a dead button); the
  social-login divider draws once and honours its authored position; the warning banner gained a
  subtitle, text alignment, its own border and corner radius, per-role font sizes and a font family;
  the device mockup keeps real phone proportions instead of stretching vertically, and `image_fit`
  applies inside the frame.
- Paywalls: legal text renders inline `[label](url)` links in the authored Link Color — which
  previously never reached the device at all; the sticky-footer subtitle takes a size and colour
  instead of being pinned at 10pt; the CTA section gained a Restore gap, up to six extra buttons
  with configurable actions, and actions on the CTA and Restore link themselves; a paywall can show
  a back chevron that returns the user to the previous screen.

## 1.0.15

- Wraps iOS 1.0.77 / Android 1.0.49. Navigation rules that branch on an answer given on an
  earlier screen now match; previously they silently fell through to the next screen in order.
  No Dart API change — the fix is entirely in the wrapped native SDKs.

## 1.0.6

- Full feature parity with the native SDK's expanded surface (wraps iOS 1.0.68 /
  Android 1.0.40). The Flutter API now covers the complete capability set: host
  approval callbacks for in-app messages, server-driven screen actions, deep links
  and promo codes, plus onboarding step and permission hooks; an inline
  `AppDNAScreenSlot` widget for embedding server-driven screens; brand-accent,
  runtime-lock, bundle-version and notification-icon reads; session-data
  get/set/clear; and SDK lifecycle and init delegates. `diagnose()` now returns the
  health report as a string and reports the Flutter SDK version. All rendering,
  business logic, networking and storage remain in the native SDK.

## 1.0.5

- `appdna_feature_parity: 1.0.65` — parity marker advanced to wrap iOS 1.0.65
  + Android 1.0.37, experiment-aware presentation. This is
  a purely-native change: the native surface managers decide treatment-vs-
  active inside `present()`, so a Flutter app embedding the native SDKs renders
  experiment treatments automatically with no Dart change. The publishable
  Flutter `version` stays at 1.0.5; the thin-wrapper Dart catch-up (if any) is
  owned. Flutter remains a thin wrapper per ADR-001.
- `appdna_feature_parity: 1.0.64` — Flutter now wraps iOS 1.0.64 + Android
  1.0.36, hard SDK suspension. Adds the codegen'd
  `AppDNALifecycleDelegate` interface (`onSdkRuntimeLocked` /
  `onSdkRuntimeUnlocked`) so hosts can react to backend-driven SDK lock
  state changes. Lock state arrives on the `/sdk/bootstrap` response's
  new optional `runtime_lock` object when the tenant has been per-key-
  suspended (day 20+ of billing overdue, via the sweep) or
  cancelled. Flutter remains a thin wrapper per ADR-001: enforcement
  lives in the native layer (iOS 1.0.64 / Android 1.0.36).

## 1.0.4

- `appdna_feature_parity: 1.0.63` — Flutter now wraps iOS 1.0.63 + Android
  1.0.35, the cross-account-entitlement-leak follow-up. The 1.0.3
  migration-tolerant policy (granting untagged historical purchases to
  whoever was currently identified) is now **scoped to the device's
  first identified user**, so an SDK-paywall-during-onboarding purchase
  made before `identify(...)` was called can only be claimed by the
  legitimate first user — a later user-switch on the same device is
  denied. Device QA reproduced the original leak; this release closes it.
  **No Dart code changes** — hosts pick up the fix automatically by
  upgrading the Flutter package.

## 1.0.3

- `appdna_feature_parity: 1.0.62` — Flutter now wraps iOS 1.0.62 + Android
  1.0.34, the cross-account-entitlement-leak hotfix. Both halves of the
  fix (write-side per-user `appAccountToken` / `obfuscatedAccountId`
  binding via `AppAccountTokenResolver`; read-side filter on every
  device-level entitlement read via `EntitlementOwnerFilter`) ship in the
  bundled native iOS + Android — **no Dart code changes**, hosts pick up
  the fix automatically by upgrading the Flutter package.

## 1.0.2

- codegen artifacts for `AppDNAEnvironment` DTO + delegate
  interfaces shipped under `lib/generated/` (autogenerated; do not hand-
  edit). `appdna_feature_parity: 1.0.61` — Flutter now wraps iOS 1.0.61
  (entitlement-aware paywall triggers + restore routing) plus the
  Android catch-up. No Dart code changes from the parity
  bump — the new behavior ships in the bundled native iOS + Android.
- Test runner: `shared_fixtures_test.dart` runner self-check moved
  inside a `test()` block so Flutter 3.41+ doesn't throw
  `OutsideTestException` at file-load time.

## 1.0.1

- Fix build errors and add smoke tests
- Add repository field to pubspec.yaml
- Add MIT LICENSE file

## 1.0.0

- Initial release
- Core SDK: configure, identify, track, reset
- Push notifications module
- Billing module (StoreKit 2 / Google Play Billing)
- Onboarding flows
- Paywall presentation
- Offline-first architecture
- Config bundle support
