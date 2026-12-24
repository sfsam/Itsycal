//
//  NewItemViewController.m
//  Itsycal
//
//  Created by Jan Perna Monnerjan on 24.12.26.
//  Copyright © 2026 mowglii.com. All rights reserved.
//

#import "NewItemViewController.h"
#import "EventViewController.h"
#import "ReminderViewController.h"
#import "MoThemeView.h"
#import "EventCenter.h"

@implementation NewItemViewController
{
    NSSegmentedControl *_segmented;
    EventViewController *_eventVC;
    ReminderViewController *_reminderVC;
    NSViewController *_currentVC; // the form being shown
}

- (void)loadView
{
    MoThemeView *view = [MoThemeView new];
    _segmented = [NSSegmentedControl segmentedControlWithLabels:@[NSLocalizedString(@"Event", @""),
                                                                  NSLocalizedString(@"Reminder", @"")]
                                                   trackingMode:NSSegmentSwitchTrackingSelectOne
                                                         target:self
                                                         action:@selector(segmentChanged:)];
    _segmented.selectedSegment = 0;
    _segmented.translatesAutoresizingMaskIntoConstraints = NO;
    [view addSubview:_segmented];
    [NSLayoutConstraint activateConstraints:@[
        [_segmented.centerXAnchor constraintEqualToAnchor:view.safeAreaLayoutGuide.centerXAnchor],
        [_segmented.topAnchor constraintEqualToAnchor:view.safeAreaLayoutGuide.topAnchor constant:10],
    ]];
    self.view = view;
    
    _eventVC = [EventViewController new];
    _eventVC.ec = self.ec;
    _eventVC.enclosingPopover = self.enclosingPopover;
    _eventVC.cal = self.cal;
    _eventVC.calSelectedDate = self.calSelectedDate;
    _eventVC.eventUndoManager = self.itemUndoManager;
    _reminderVC = [ReminderViewController new];
    _reminderVC.ec = self.ec;
    _reminderVC.enclosingPopover = self.enclosingPopover;
    _reminderVC.cal = self.cal;
    _reminderVC.calSelectedDate = self.calSelectedDate;
    _reminderVC.reminderUndoManager = self.itemUndoManager;
    
    // Start with a new event, unless only reminders can be added.
    if (!self.ec.calendarAccessGranted &&
        self.ec.remindersAuthorizationStatus == EKAuthorizationStatusFullAccess) {
        _segmented.selectedSegment = 1;
        [self showReminder];
    }
    else {
        [self showEvent];
    }
}

- (void)showForm:(NSViewController *)form
{
    // Don't let Return click the hidden form's Save button. Each form
    // sets its own default button when it appears.
    self.view.window.defaultButtonCell = nil;

    // Remove the current view
    [_currentVC.view removeFromSuperview];
    [_currentVC removeFromParentViewController];
    
    // Add the new one below the switch
    _currentVC = form;
    [self addChildViewController:form];
    form.view.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:form.view];
    NSLayoutGuide *safeArea = self.view.safeAreaLayoutGuide;
    [NSLayoutConstraint activateConstraints:@[
        [form.view.topAnchor constraintEqualToAnchor:_segmented.bottomAnchor],
        [form.view.bottomAnchor constraintEqualToAnchor:safeArea.bottomAnchor],
        [form.view.leftAnchor constraintEqualToAnchor:safeArea.leftAnchor],
        [form.view.rightAnchor constraintEqualToAnchor:safeArea.rightAnchor],
    ]];
}

- (void)segmentChanged:(id)sender
{
    if (_segmented.selectedSegment == 0) {
        [self showEvent];
    }
    else if (self.ec.remindersAuthorizationStatus == EKAuthorizationStatusNotDetermined) {
        __weak __typeof(self) weakSelf = self;
        [self.ec requestRemindersAccessWithCompletion:^{
            [weakSelf reminderAccessAnswered];
        }];
    }
    else {
        [self showReminder];
    }
}

- (void)reminderAccessAnswered
{
    // The user may have switched back to Event in the meantime.
    if (_segmented.selectedSegment == 1) {
        [self showReminder];
    }
}

// Show the new event form, or a message if events can't be added.
- (void)showEvent
{
    if (!self.ec.calendarAccessGranted) {
        [self showMessage:[NSString stringWithFormat:@"%@\n\n%@",
            NSLocalizedString(@"Calendar access was denied.", @""),
            NSLocalizedString(@"Itsycal is more useful when you allow it to add events to your calendars. You can change this setting in System Settings › Privacy & Security › Calendars.", @"")]];
        return;
    }
    if (![self hasEditableListForMask:EKEntityMaskEvent]) {
        [self showMessage:[NSString stringWithFormat:@"%@\n\n%@",
            NSLocalizedString(@"There are no modifiable calendars.", @""),
            NSLocalizedString(@"Itsycal cannot create a new event unless there is at least one calendar you have permission to modify.", @"")]];
        return;
    }
    [self showForm:_eventVC];
}

// Show the new reminder form, or a message if reminders can't be added.
- (void)showReminder
{
    if (self.ec.remindersAuthorizationStatus != EKAuthorizationStatusFullAccess) {
        [self showMessage:NSLocalizedString(@"Reminders access denied. You can change this setting in System Settings › Privacy & Security › Reminders", @"")];
        return;
    }
    if (![self hasEditableListForMask:EKEntityMaskReminder]) {
        [self showMessage:[NSString stringWithFormat:@"%@\n\n%@",
            NSLocalizedString(@"There are no modifiable reminder lists.", @""),
            NSLocalizedString(@"Itsycal cannot create a new reminder unless there is at least one list you have permission to modify.", @"")]];
        return;
    }
    [self showForm:_reminderVC];
}

// Are there calendars (or reminder lists) that can be modified and
// hold events (or reminders)?
- (BOOL)hasEditableListForMask:(EKEntityMask)mask
{
    for(id obj in [self.ec sourcesAndCalendars]) {
        if([obj isKindOfClass:[CalendarInfo class]] && ((CalendarInfo *) obj).calendar.allowsContentModifications && ((CalendarInfo *)obj).calendar.allowedEntityTypes & mask) {
            return YES;
        }
    }
    return NO;
}

- (void)showMessage:(NSString *)message
{
    NSTextField *label = [NSTextField wrappingLabelWithString:message];
    label.alignment = NSTextAlignmentCenter;
    label.translatesAutoresizingMaskIntoConstraints = NO;
    // Keep the label at its natural height, so the popover shrinks.
    [label setContentHuggingPriority:999 forOrientation:NSLayoutConstraintOrientationVertical];
    NSView *view = [NSView new];
    [view addSubview:label];
    [NSLayoutConstraint activateConstraints:@[
        [label.widthAnchor constraintEqualToConstant:240],
        [label.topAnchor constraintEqualToAnchor:view.topAnchor constant:20],
        [label.bottomAnchor constraintEqualToAnchor:view.bottomAnchor constant:-20],
        [label.leadingAnchor constraintEqualToAnchor:view.leadingAnchor constant:20],
        [label.trailingAnchor constraintEqualToAnchor:view.trailingAnchor constant:-20],
    ]];
    NSViewController *messageVC = [NSViewController new];
    messageVC.view = view;
    [self showForm:messageVC];
}

@end
