/// The one place the app asks what time it is.
///
/// A direct DateTime.now() call makes the app's output depend on the day it
/// happens to run, and this app draws the day into its screens: the streak, the
/// daily count, the attempt date. That is how the store frames came to differ
/// from the goldens they are compared against - the frames were recorded on one
/// day and the comparison runs on another, so the check was red every day.
///
/// Everything that needs "now" reads appClock. The capture test pins it, so a
/// frame is a picture of the app rather than a picture of the calendar.
DateTime Function() appClock = DateTime.now;
