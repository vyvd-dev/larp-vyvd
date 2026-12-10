//! Frame pacing: the title sets a frame interval and waits for each frame
//! to begin. Ours is a clock started by the first interval set, ticking
//! once per interval; the token is the frame number. Each event kind
//! (origin, vblank, flip) happens once per tick, so two waits for the same
//! kind never end on the same tick: the title polls the origin
//! with "token on time-out" (starting its next frame at once) and is paced
//! by a blocking wait for the flip before each present.
//!
//! shortcut: event offsets are ignored (every event is at the tick); tie
//! the clock to presentation if a title paces by them.
//!
//! `LARP_FRAME_RATE` (`larp_core::pacing`, the one parser the settings and
//! the display modes read too) puts our interval in place of the title's:
//! `0`/`uncap`/`unlimited` is a zero interval, so every wait ends at once and
//! the run is limited by the frame's work, not by a 60 Hz tick; a number is
//! that rate. Unset, the title's own interval paces as before.
#![allow(clippy::not_unsafe_ptr_arg_deref)]

use std::sync::Mutex;
use std::sync::atomic::{AtomicU32, AtomicU64, Ordering};
use std::time::{Duration, Instant};

use crate::object::{HRESULT, S_FALSE, S_OK, This};

/// What a wait returns when its time is up first.
const TIMEOUT: HRESULT = S_FALSE;
/// The frame-origin event: the one that starts frames and makes tokens.
const ORIGIN: u32 = 0;
/// Make the frame's token even if the wait times out (the title starts the
/// frame early).
const TOKEN_ON_TIMEOUT: u32 = 2;
const SIXTIETH: Duration = Duration::from_micros(16_667);

struct Clock {
    start: Instant,
    interval: Duration,
    /// The tick number at `start` (ticks go on across interval changes).
    first: u64,
}

static CLOCK: Mutex<Option<Clock>> = Mutex::new(None);
static FRAME: AtomicU64 = AtomicU64::new(0);
/// When the last frame began, for even pacing ([`even_pacing`]).
static LAST_BEGIN: Mutex<Option<Instant>> = Mutex::new(None);

/// `LARP_EVEN_PACING=1`: frames begin at least one interval apart, never
/// sooner to catch up (see [`wait`]). Off unless set. (Zelbrad/VIda-LARP 6426a77.)
fn even_pacing() -> bool {
    static ON: std::sync::OnceLock<bool> = std::sync::OnceLock::new();
    *ON.get_or_init(|| {
        let on = std::env::var("LARP_EVEN_PACING").is_ok_and(|v| v.trim() == "1");
        if on {
            tracing::info!("frame pacing: even (a frame begins at least one interval after the last, never sooner to catch up)");
        }
        on
    })
}

fn clock() -> std::sync::MutexGuard<'static, Option<Clock>> {
    CLOCK.lock().unwrap_or_else(|e| e.into_inner())
}

/// Device method: a frame every `length` microseconds. The period is how
/// many intervals a frame may take to reach the display (pipeline depth),
/// not part of the rate.
pub(crate) extern "system" fn set_interval(
    _: This,
    _output: This,
    length: u32,
    _period: u32,
    _flags: u32,
) -> HRESULT {
    let interval = match length {
        0 => SIXTIETH,
        us => Duration::from_micros(u64::from(us)),
    };
    REQUESTED_US.store(u64::try_from(interval.as_micros()).unwrap_or(u64::MAX), Ordering::Relaxed);
    let selected = selected_interval(interval);
    tracing::info!(?interval, ?selected, "frame interval: requested and selected");
    start_clock(selected);
    S_OK
}

/// The interval the title last asked for, in microseconds (0: none yet).
static REQUESTED_US: AtomicU64 = AtomicU64::new(0);
/// The frame-rate cap of the title's settings as last applied (the F10
/// menu's or `settings.ini`'s `frame_rate`): `0` is the title's own "no limit"
/// (`uncap`), [`NO_SETTING`] before any.
static SETTING_RATE: AtomicU32 = AtomicU32::new(NO_SETTING);
const NO_SETTING: u32 = u32::MAX;

/// The cap that paces the clock: `LARP_FRAME_RATE` when set
/// (`larp_core::pacing`; it fixes the setting), else the settings' `frame_rate`
/// as last applied. `Some(ZERO)` is no cap at all (`uncap`, #3480). `None`
/// before the settings were first applied: the title's own interval.
fn cap_interval() -> Option<Duration> {
    let rate = match larp_core::pacing::asked_rate() {
        Some(rate) => rate,
        None => match SETTING_RATE.load(Ordering::Relaxed) {
            NO_SETTING => return None,
            0 => larp_core::pacing::Rate::Uncut,
            fps => larp_core::pacing::Rate::Fps(fps.min(1000)),
        },
    };
    Some(rate.interval())
}

/// The title's frame-rate cap now, in frames a second (0: uncapped or not
/// yet known). `LARP_FRAME_RATE` fixes it when set, else the settings'
/// `frame_rate` as last applied. This is the **maximum** the title aims for,
/// not the rate a frame happened to take.
pub fn target_fps() -> u32 {
    target_fps_from(larp_core::pacing::asked_rate(), SETTING_RATE.load(Ordering::Relaxed))
}

/// [`target_fps`] from the raw pieces, so it can be tested without touching
/// the process environment.
fn target_fps_from(asked: Option<larp_core::pacing::Rate>, setting: u32) -> u32 {
    match asked {
        Some(rate) => rate.title(),
        None if setting == NO_SETTING => 0,
        None => setting.min(1000),
    }
}

/// The clock's interval for one the title asked for: the cap's, where there
/// is one. After a change of the cap in a run the title goes on asking for
/// the interval of the cap before (#3556: 30 picked in F10 ran at 40-42, a
/// change to 60 stayed at 30), and for caps over 60 it asks for 60 Hz; so the
/// cap paces, not the title's ask (#3563).
fn selected_interval(interval: Duration) -> Duration {
    cap_interval().unwrap_or(interval)
}

/// The clock runs at `interval` from now, after the last tick handed out.
fn start_clock(interval: Duration) {
    let first = LAST.iter().map(|t| t.load(Ordering::Relaxed)).max().unwrap_or(0);
    *clock() = Some(Clock { start: Instant::now(), interval, first });
}

/// The title's settings applied a frame-rate cap of `rate` frames a second
/// (`frame_rate`, field 0x660; 0 = `uncap`). The clock is set again at once
/// ([`selected_interval`]): the title's own ask lags a change by one.
pub fn setting_rate(rate: u32) {
    if SETTING_RATE.swap(rate, Ordering::Relaxed) == rate {
        return;
    }
    let requested = REQUESTED_US.load(Ordering::Relaxed);
    if requested == 0 {
        return; // set_interval has not run yet; it reads the rate then.
    }
    let interval = Duration::from_micros(requested);
    let selected = selected_interval(interval);
    if clock_interval() != selected {
        tracing::info!(rate, ?interval, ?selected, "frame interval: the settings' frame-rate cap changed");
        start_clock(selected);
    }
}

/// The clock's interval now (a sixtieth before the title set one).
fn clock_interval() -> Duration {
    clock().as_ref().map_or(SIXTIETH, |c| c.interval)
}

/// Device method: events are scheduled at every tick.
pub(crate) extern "system" fn schedule(
    _: This,
    _kind: u32,
    _offset: u32,
    _list: *const u8,
    _flags: u32,
) -> HRESULT {
    S_OK
}

/// Frames begun so far (frame waits that ended).
pub fn current() -> u64 {
    FRAME.load(Ordering::Relaxed)
}

/// Per event kind (origin, vblank, flip and later kinds): the last tick a
/// wait for it ended on.
static LAST: [AtomicU64; 3] = [const { AtomicU64::new(0) }; 3];

fn last(kind: u32) -> &'static AtomicU64 {
    &LAST[(kind as usize).min(LAST.len() - 1)]
}

/// The next tick after now and after the last one a wait for `kind` ended
/// on (an event happens once per tick: a wait woken a little early must not
/// let the next one end on the same tick), and how long until it.
fn next_tick(kind: u32) -> (u64, Duration, Duration) {
    let mut clock = clock();
    let c = clock.get_or_insert_with(|| Clock {
        start: Instant::now(),
        interval: SIXTIETH,
        first: 0,
    });
    if c.interval.is_zero() {
        // No wait: every wait ends at once, on a tick of its own.
        let tick = last(kind).load(Ordering::Relaxed) + 1;
        return (tick, Duration::ZERO, Duration::ZERO);
    }
    let elapsed = c.start.elapsed().as_nanos();
    let interval = c.interval;
    let interval_ns = interval.as_nanos().max(1);
    let tick =
        (c.first + (elapsed / interval_ns + 1) as u64).max(last(kind).load(Ordering::Relaxed) + 1);
    let at = u128::from(tick - c.first) * interval_ns;
    (
        tick,
        Duration::from_nanos(at.saturating_sub(elapsed) as u64),
        interval,
    )
}
/// Device method: blocks until the next tick (or the time-out); an origin
/// wait then hands out the new frame's token. Other events keep the token
/// the title passes. Ticks are absolute (start plus whole intervals), so
/// lateness never accumulates.
pub(crate) extern "system" fn wait(
    _: This,
    kind: u32,
    timeout_ms: u32,
    _list: *const u8,
    flags: u32,
    token: *mut u64,
) -> HRESULT {
    larp_tracy::title_thread_name("title: waits for frame events");
    let _zones = crate::submitzones::enter(crate::submitzones::Place::FrameWait);
    let origin = kind == ORIGIN;
    let (mut tick, mut wait, interval) = next_tick(kind);
    let limit = Duration::from_millis(u64::from(timeout_ms));
    // A poll: its time is up before the clock's next tick can come.
    let _timed = crate::framewaits::call(if limit < interval {
        crate::framewaits::Call::EventPoll
    } else {
        crate::framewaits::Call::EventWait
    });
    // A blocking wait for an event that has happened since the last wait
    // for it ended (a frame took longer than a tick) ends at once, on the
    // tick that passed: sleeping on to the next one cost 17 ms of every
    // 730 ms frame (one run: "2.0 frame waits sleeping 16.8 ms"). Polls (a
    // time-out shorter than a tick) answer as before.
    let even = origin && even_pacing() && limit >= clock_interval();
    if even {
        // Even pacing (`LARP_EVEN_PACING=1`): a frame begins one interval after the last one
        // began, or at once if it is late, but never sooner. On the grid a late frame is
        // followed by one begun at once to catch up (presents 14 ms apart after 45 ms ones at a
        // 33 ms cap), which frame generation shows as a judder.
        let begun = *LAST_BEGIN.lock().unwrap_or_else(|e| e.into_inner());
        let now = Instant::now();
        wait = begun.map_or(Duration::ZERO, |b| (b + clock_interval()).saturating_duration_since(now));
    } else if limit >= wait
        && tick > last(kind).load(Ordering::Relaxed) + 1
    {
        tick -= 1;
        wait = Duration::ZERO;
    }
    crate::framewaits::slept(wait.min(limit).as_micros() as u64);
    let hr = if wait > limit {
        std::thread::sleep(limit);
        TIMEOUT
    } else {
        std::thread::sleep(wait);
        last(kind).fetch_max(tick, Ordering::Relaxed);
        if even {
            // The begin kept on the even schedule when on time (the sleep's few hundred
            // microseconds over do not add up), moved to now when late.
            let now = Instant::now();
            let mut begun = LAST_BEGIN.lock().unwrap_or_else(|e| e.into_inner());
            let target = begun.map_or(now, |b| b + clock_interval());
            *begun = Some(if now.saturating_duration_since(target) < Duration::from_millis(2) { target } else { now });
        }
        S_OK
    };
    #[cfg(feature = "diagnostics")]
    {
        use crate::copystat::{C, add};
        add(C::PaceWaits, 1);
        add(C::PaceUs, wait.min(limit).as_micros() as u64);
    }
    // A frame begun on a time-out takes no tick: its flip still does.
    if origin && (hr == S_OK || flags & TOKEN_ON_TIMEOUT != 0) {
        // Tokens count frames (consecutive), not ticks.
        let frame = FRAME.fetch_add(1, Ordering::Relaxed) + 1;
        // The title's frame as it begins one: the origin event's new token.
        larp_tracy::frame_mark_named!("title frame (origin event)");
        crate::host::tick();
        crate::stall::start();
        crate::reflex::submit_begin();
        if !token.is_null() {
            // SAFETY: checked non-null; the title passes its token.
            unsafe { token.write(frame) };
        }
    }
    #[cfg(feature = "diagnostics")]
    tracing::trace!(
        kind,
        timeout_ms,
        flags,
        hr,
        tick,
        wait_us = wait.as_micros() as u64,
        frame = current(),
        "frame wait: returned"
    );
    hr
}

/// Device method: no statistics are kept, so none are returned.
pub(crate) extern "system" fn statistics(
    _: This,
    _token: u64,
    _kinds: u32,
    count: *mut u32,
    _out: *mut u8,
) -> HRESULT {
    if !count.is_null() {
        // SAFETY: checked non-null.
        unsafe { count.write(0) };
    }
    S_OK
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn the_settings_cap_paces_in_place_of_the_titles_stale_ask() {
        if std::env::var_os("LARP_FRAME_RATE").is_some() {
            return;
        }
        let ask = Duration::from_micros(33_333);
        SETTING_RATE.store(NO_SETTING, Ordering::Relaxed);
        assert_eq!(selected_interval(ask), ask);
        SETTING_RATE.store(60, Ordering::Relaxed);
        assert_eq!(selected_interval(ask), Duration::from_nanos(16_666_666));
        SETTING_RATE.store(40, Ordering::Relaxed);
        assert_eq!(selected_interval(SIXTIETH), Duration::from_millis(25));
        SETTING_RATE.store(120, Ordering::Relaxed);
        assert_eq!(selected_interval(SIXTIETH), Duration::from_nanos(8_333_333));
        SETTING_RATE.store(0, Ordering::Relaxed);
        assert_eq!(selected_interval(ask), Duration::ZERO);
        SETTING_RATE.store(NO_SETTING, Ordering::Relaxed);
    }

    #[test]
    fn a_zero_interval_never_waits() {
        *clock() = Some(Clock {
            start: Instant::now(),
            interval: Duration::ZERO,
            first: 0,
        });
        let (tick, wait, _) = next_tick(0);
        assert_eq!(wait, Duration::ZERO, "a zero interval slept");
        assert!(tick >= 1);
        *clock() = None;
    }

    #[test]
    fn target_fps_uses_the_request_then_the_setting_and_clamps() {
        use larp_core::pacing::Rate;
        assert_eq!(target_fps_from(Some(Rate::Fps(30)), 60), 30);
        assert_eq!(target_fps_from(Some(Rate::Fps(144)), 60), 144);
        // `uncap` / 0 is uncapped: the SDK's maxFPS 0 disables its limiter.
        assert_eq!(target_fps_from(Some(Rate::Uncut), 60), 0);
        // Without a request the settings' `frame_rate` is used, including 0.
        assert_eq!(target_fps_from(None, 30), 30);
        assert_eq!(target_fps_from(None, 0), 0);
        assert_eq!(target_fps_from(None, 5000), 1000);
        // Settings not applied yet: no cap known.
        assert_eq!(target_fps_from(None, NO_SETTING), 0);
    }
}
