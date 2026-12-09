//
//  MoCalendar.h
//
//
//  Created by Sanjay Madan on 11/13/14.
//  Copyright (c) 2014 mowglii.com. All rights reserved.
//

#import <AppKit/AppKit.h>
#import "MoDate.h"

@class TooltipController;
@protocol TooltipContent;

// A bit mask for days-of-the-week.
// Used to select columns to highlight.
typedef NS_OPTIONS(NSInteger, DOWMask) {
    DOWMaskNone = 0,
    DOWMaskSun  = 1 << 0,
    DOWMaskMon  = 1 << 1,
    DOWMaskTue  = 1 << 2,
    DOWMaskWed  = 1 << 3,
    DOWMaskThu  = 1 << 4,
    DOWMaskFri  = 1 << 5,
    DOWMaskSat  = 1 << 6,
};

@class MoCalCell;
@protocol MoCalendarDelegate;

// =========================================================================
// MoCalendar
// =========================================================================

@interface MoCalendar : NSView

// The month this calendar displays.
// Only the month and year fields are used.
@property (nonatomic) MoDate monthDate;

// The selected date. Might be in monthDate or in
// the portion of the previous or next month that
// is shown in the calendar.
@property (nonatomic) MoDate selectedDate;

// The first and last dates displayed by the calendar.
@property (nonatomic, readonly) MoDate firstDate;
@property (nonatomic, readonly) MoDate lastDate;

// Today's date.
@property (nonatomic) MoDate todayDate;

// The day of the week on which the week starts.
// 0...6; 0=Sunday, 1=Monday,... 6=Saturday
@property (nonatomic) NSInteger weekStartDOW;

// Is the week of the year column showing?
@property (nonatomic) BOOL showWeeks;

// Should calendar show dots under days with events?
@property (nonatomic) BOOL showEventDots;

// Should event dots use calendar colors?
@property (nonatomic) BOOL useColoredDots;

@property (nonatomic) BOOL showEventTitles;

// DOW colums to highlight
@property (nonatomic) DOWMask highlightedDOWs;

// Should calendar draw an outline around the current month?
@property (nonatomic) BOOL doNotDrawOutlineAroundCurrentMonth;

// Shows tooltips for days with events and for the calendar's buttons.
@property (nonatomic, weak) TooltipController *tooltipController;

@property (nonatomic, weak) id<MoCalendarDelegate> delegate;

// Double-click handling
@property (nonatomic, weak) id target;
@property (nonatomic) SEL doubleAction;

- (IBAction)showPreviousMonth:(id)sender;
- (IBAction)showNextMonth:(id)sender;
- (IBAction)showTodayMonth:(id)sender;
- (void)reloadData;
- (void)highlightCellsFromDate:(MoDate)startDate toDate:(MoDate)endDate withColor:(NSColor *)color;
- (void)unhighlightCells;

@end

// =========================================================================
// MoCalendarDelegate
// =========================================================================

@protocol MoCalendarDelegate <NSObject>

- (void)calendarUpdated:(MoCalendar *)cal;
- (void)calendarSelectionChanged:(MoCalendar *)cal;

// Return an array of up to 3 colors.
// - Nil means there is no dot.
// - An empty array means there is a single dot in the default theme color.
// - Otherwise, there are up to 3 dots with the given colors.
- (NSArray<NSColor *> *)dotColorsForDate:(MoDate)date useColor:(BOOL)useColor;

// The tooltip for a day, or nil if the day has no events.
- (id<TooltipContent>)tooltipContentForDate:(MoDate)date;

@optional
- (void)configureEventDisplayForCell:(MoCalCell *)cell;

@end

