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
    
    [self showForm:_eventVC];
}

- (void)showForm:(NSViewController *) form
{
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
    if(_segmented.selectedSegment == 0) {
        [self showForm:_eventVC];
    } else if (_segmented.selectedSegment == 1) {
        [self showForm:_reminderVC];
    }
}

@end
