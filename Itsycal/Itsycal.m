//
//  Itsycal.m
//  Itsycal
//
//  Created by Sanjay Madan on 2/3/15.
//  Copyright (c) 2015 mowglii.com. All rights reserved.
//

#import "Itsycal.h"

// NSUserDefaults keys
NSString * const kPinItsycal = @"PinItsycal";
NSString * const kShowEventDays = @"ShowEventDays";
NSString * const kShowWeeks = @"ShowWeeks";
NSString * const kWeekStartDOW = @"WeekStartDOW";
NSString * const kHighlightedDOWs = @"HighlightedDOWs";
NSString * const kKeyboardShortcut = @"GlobalShortcut";
NSString * const kMenuBarIconType = @"MenuBarIconType";
NSString * const kShowMonthInIcon = @"ShowMonthInIcon";
NSString * const kShowDayOfWeekInIcon = @"ShowDayOfWeekInIcon";
NSString * const kShowMeetingIndicator = @"ShowMeetingIndicator";
NSString * const kAllowOutsideApplicationsFolder = @"AllowOutsideApplicationsFolder";
NSString * const kClockFormat = @"ClockFormat";
NSString * const kHideIcon = @"HideIcon";
NSString * const kShowEventTitleInMenuBar = @"ShowEventTitleInMenuBar";
NSString * const kShowTomorrowEventInMenuBar = @"ShowTomorrowEventInMenuBar";
NSString * const kShowLocation = @"ShowLocation";
NSString * const kShowEventDots = @"kShowEventDots";
NSString * const kUseColoredDots = @"UseColoredDots";
NSString * const kBeepBeepOnTheHour = @"BeepBeepOnTheHour";
NSString * const kBaselineOffset = @"BaselineOffset";
NSString * const kEnableMeetingButtonIndefinitely = @"EnableMeetingButtonIndefinitely";
NSString * const kDoNotDrawOutlineAroundCurrentMonth = @"DoNotDrawOutlineAroundCurrentMonth";
NSString * const kShowDaysWithNoEventsInAgenda = @"ShowDaysWithNoEventsInAgenda";
NSString * const kShowCompletedReminders = @"ShowCompletedReminders";
NSString * const kShowOverdueReminders = @"ShowOverdueReminders";
NSString * const kOverdueSectionExpanded = @"OverdueSectionExpanded";
NSString * const kShowEventPopoverOnHover = @"ShowEventPopoverOnHover";
NSString * const kDoNotCheckLoginItemStatus = @"DoNotCheckLoginItemStatus";
NSString * const kWindowPosition = @"WindowPosition";
NSString * const kTimerEndDate = @"TimerEndDate";
NSString * const kTimerRecentMinutes = @"TimerRecentMinutes";

@implementation NSDate (HasNoEvents)

- (BOOL)hasNoEvents
{
    NSNumber *num = objc_getAssociatedObject(self, @selector(hasNoEvents));
    return [num boolValue];
}

- (void)setHasNoEvents:(BOOL)hasNoEvents
{
    objc_setAssociatedObject(self, @selector(hasNoEvents), @(hasNoEvents), OBJC_ASSOCIATION_RETAIN);
}

@end
