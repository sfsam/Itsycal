//
//  ReminderViewController.m
//  Itsycal
//
//  Created by Jan Perna Monnerjan on 04.12.26.
//  Copyright © 2026 mowglii.com. All rights reserved.
//

#import "ReminderViewController.h"
#import "MoThemeView.h"
#import "EventCenter.h"
#import "MoVFLHelper.h"

@implementation ReminderViewController
{
    NSTextField *_title, *_notes;
    NSButton *_saveButton;
    NSPopUpButton *_listPopup;
    NSButton *_dateCheckbox, *_timeCheckbox;
    NSDatePicker *_datePicker, *_timePicker;
    BOOL _didSetInitialValues;
}

- (void)loadView
{
    // View controller content view
    NSView *v = [NSView new];
    
    // TextField maker
    NSTextField* (^txt)(NSString*, BOOL) = ^NSTextField* (NSString *stringValue, BOOL isEditable)
    {
        NSTextField *txt;
        if (isEditable) {
            txt = [NSTextField textFieldWithString:@""];
            txt.placeholderString = stringValue;
            txt.bezeled = NO;
            txt.focusRingType = NSFocusRingTypeNone;
            txt.drawsBackground = NO;
        }
        else {
            txt = [NSTextField labelWithString:stringValue];
            txt.alignment = NSTextAlignmentRight;
        }
        [v addSubview:txt];
        return txt;
    };
    
    // PopUpButton maker
    NSPopUpButton* (^popup)(SEL) = ^NSPopUpButton* (SEL action) {
        NSPopUpButton *pop = [NSPopUpButton new];
        pop.target = self;
        pop.action = action;
        pop.menu.autoenablesItems = NO;
        [v addSubview:pop];
        return pop;
    };
    
    // Datepicker maker
    NSDatePicker* (^picker)(void) = ^NSDatePicker* () {
        NSDatePicker *picker = [NSDatePicker new];
        picker.datePickerStyle = NSDatePickerStyleTextField;
        picker.locale = NSLocale.currentLocale;
        picker.bezeled = NO;
        picker.bordered = NO;
        picker.drawsBackground = NO;
        picker.datePickerElements = NSDatePickerElementFlagYearMonthDay | NSDatePickerElementFlagHourMinute;
        [v addSubview:picker];
        return picker;
    };
    
    // Button maker
    NSButton* (^btn)(NSString*, id, SEL) = ^NSButton* (NSString *title, id target, SEL action)
    {
        NSButton *btn = [NSButton buttonWithTitle:title target:target action:action];
        [v addSubview:btn];
        return btn;
    };
    
    // Title
    _title = txt(NSLocalizedString(@"New Reminder", @""), YES);
    _title.delegate = self;
    _title.font = [NSFont systemFontOfSize:16 weight:NSFontWeightMedium];
    
    // Date checkbox
    _dateCheckbox = [NSButton new];
    _dateCheckbox.title = NSLocalizedString(@"Date", @"");
    _dateCheckbox.target = self;
    _dateCheckbox.action = @selector(dateCheckboxClicked:);
    [_dateCheckbox setButtonType:NSButtonTypeSwitch];
    [v addSubview:_dateCheckbox];
    
    // Time checkbox
    _timeCheckbox = [NSButton new];
    _timeCheckbox.title = NSLocalizedString(@"Time", @"");
    _timeCheckbox.target = self;
    _timeCheckbox.action = @selector(timeCheckboxClicked:);
    [_timeCheckbox setButtonType:NSButtonTypeSwitch];
    [v addSubview:_timeCheckbox];
    
    // Date picker
    _datePicker = picker();
    _datePicker.datePickerElements = NSDatePickerElementFlagYearMonthDay;
    
    // Time picker
    _timePicker = picker();
    _timePicker.datePickerElements = NSDatePickerElementFlagHourMinute;
    
    // Notes
    _notes = txt(NSLocalizedString(@"Add Notes", @""), YES);
    
    // Save and Cancel button
    _saveButton = btn(NSLocalizedString(@"Save Reminder", @""), self, @selector(saveReminder:));
    _saveButton.enabled = NO;
    NSButton *cancelButton = btn(NSLocalizedString(@"Cancel", @""), self, @selector(cancelOperation:));
    
    // List popup
    _listPopup = popup(@selector(listPopupChanged:));
    _listPopup.imagePosition = NSImageOnly;
    
    
    MoVFLHelper *vfl = [[MoVFLHelper alloc] initWithSuperview:v metrics:nil views:NSDictionaryOfVariableBindings(_title, _notes, cancelButton, _saveButton, _listPopup, _dateCheckbox, _timeCheckbox, _datePicker, _timePicker)];
    [vfl :@"V:|-[_title]-[_notes]-15-[_dateCheckbox]-[_timeCheckbox]-20-[_saveButton]-|"];
    [vfl :@"H:|-[_title(>=200)]-[_listPopup]-|" :NSLayoutFormatAlignAllCenterY];
    [vfl :@"H:|-[_notes]-|"];
    [vfl :@"H:|-[_dateCheckbox]-[_datePicker]-(>=8)-|" :NSLayoutFormatAlignAllBaseline];
    [vfl :@"H:|-[_timeCheckbox]-[_timePicker]" :NSLayoutFormatAlignAllBaseline];
    [vfl :@"H:[cancelButton]-[_saveButton]-|" :NSLayoutFormatAlignAllCenterY];
    [_timePicker.leadingAnchor constraintEqualToAnchor:_datePicker.leadingAnchor].active = YES;
    for (NSView *control in @[_title, _notes, _dateCheckbox, _datePicker, _timeCheckbox, _timePicker]) {
        [control setContentHuggingPriority:999 forOrientation:NSLayoutConstraintOrientationVertical];
    }
    v.translatesAutoresizingMaskIntoConstraints = NO;
    MoThemeView *view = [MoThemeView new];
    [view addSubview:v];
    [NSLayoutConstraint activateConstraints:@[
        [v.topAnchor constraintEqualToAnchor:view.safeAreaLayoutGuide.topAnchor],
        [v.bottomAnchor constraintEqualToAnchor:view.safeAreaLayoutGuide.bottomAnchor],
        [v.leftAnchor constraintEqualToAnchor:view.safeAreaLayoutGuide.leftAnchor],
        [v.rightAnchor constraintEqualToAnchor:view.safeAreaLayoutGuide.rightAnchor],
    ]];
    self.view = view;
}

- (void)viewWillAppear
{
    [super viewWillAppear];

    if (_didSetInitialValues) return;
    _didSetInitialValues = YES;
    // If self.calSelectedDate is today, the initialStart is set to
    // the next whole hour. Otherwise, 8am of self.calselectedDate.
    NSDate *initialDate, *today = [NSDate new];
    if ([self.cal isDate:self.calSelectedDate inSameDayAsDate:today]) {
        NSInteger hour;
        [self.cal getHour:&hour minute:NULL second:NULL nanosecond:NULL fromDate:today];
        hour = (hour == 23) ? 0 : hour+1;
        initialDate = [self.cal nextDateAfterDate:today matchingUnit:NSCalendarUnitHour value:hour options:NSCalendarMatchNextTimePreservingSmallerUnits];
    }
    else {
        initialDate = [self.cal dateBySettingHour:8 minute:0 second:0 ofDate:self.calSelectedDate options:0];
    }
    
    // Initial values
    _datePicker.dateValue = initialDate;
    _timePicker.dateValue = initialDate;
    _dateCheckbox.state = NSControlStateValueOn;
    _timeCheckbox.state = NSControlStateValueOff;
    [self updateDateControls];
    
    NSImage* (^coloredDot)(NSColor *) = ^NSImage* (NSColor *color) {
        return [NSImage imageWithSize:NSMakeSize(8, 8) flipped:NO drawingHandler:^BOOL(NSRect dstRect) {
            [color set];
            [[NSBezierPath bezierPathWithOvalInRect:NSMakeRect(0, 0, 8, 8)] fill];
            return YES;
        }];
    };
    
    
    // Populate reminder list popup.
    NSString *defaultReminderListIdentifier = [self.ec defaultReminderListIdentifier];
    NSArray *sourcesAndCalendars = [self.ec sourcesAndCalendars];
    EKSource *currentSource = nil;
    [_listPopup.menu removeAllItems];
    for (id obj in sourcesAndCalendars) {
        if ([obj isKindOfClass:[NSString class]]) continue; // Skip Sources
        CalendarInfo *calInfo = obj;
        // Only add menu items for reminder lists
        if (calInfo.calendar.allowsContentModifications &&
            (calInfo.calendar.allowedEntityTypes & EKEntityMaskReminder)) {
            // Add a Source item to the menu if necessary.
            if (![calInfo.calendar.source isEqualTo:currentSource]) {
                if (_listPopup.menu.itemArray.count != 0) {
                    [_listPopup.menu addItem:[NSMenuItem separatorItem]];
                }
                NSMenuItem *sourceItem = [NSMenuItem new];
                // MacOS 13 sometimes returns nil for non-iCloud source titles.
                sourceItem.title   = calInfo.calendar.source.title ?: @"???";
                sourceItem.enabled = NO;
                [_listPopup.menu addItem:sourceItem];
                currentSource = calInfo.calendar.source;
            }
            NSMenuItem *calItem = [NSMenuItem new];
            calItem.title = calInfo.calendar.title;
            calItem.image = coloredDot(calInfo.calendar.color);
            calItem.representedObject   = calInfo.calendar.calendarIdentifier;
            calItem.preferredImageVisibility = NSMenuItemImageVisibilityVisible;
            [_listPopup.menu addItem:calItem];
            if ([calInfo.calendar.calendarIdentifier isEqualToString:defaultReminderListIdentifier]) {
                [_listPopup selectItem:calItem];
            }
        }
    }
    // If there is no default list, select the first valid list
    if (_listPopup.selectedItem.representedObject == nil) {
        for (NSMenuItem *item in _listPopup.menu.itemArray) {
            if (item.representedObject != nil) {
                [_listPopup selectItem:item];
                break;
            }
        }
    }
}

- (void)viewDidAppear
{
    [super viewDidAppear];
    self.view.window.defaultButtonCell = _saveButton.cell;

}

- (void)saveReminder:(id)sender
{

    NSCharacterSet *whitespaceSet = [NSCharacterSet whitespaceAndNewlineCharacterSet];
    EKReminder *reminder = [self.ec newReminder];
    reminder.title = [_title.stringValue stringByTrimmingCharactersInSet:whitespaceSet];
    NSString *notes = [_notes.stringValue stringByTrimmingCharactersInSet:whitespaceSet];
    if(notes.length > 0) {
        reminder.notes = notes;
    }
    // Get the list to save the reminder to
    NSString *listID = _listPopup.selectedItem.representedObject;
    for (id obj in [self.ec sourcesAndCalendars]) {
        if (![obj isKindOfClass:[CalendarInfo class]]) continue;
        EKCalendar *list = ((CalendarInfo *)obj).calendar;
        if([list.calendarIdentifier isEqualToString:listID]) {
            reminder.calendar = list;
            break;
        }
    }
    // Set time and date
    if (_dateCheckbox.state == NSControlStateValueOn) {
        NSCalendar *calendar = [NSCalendar calendarWithIdentifier:NSCalendarIdentifierGregorian];
        
        NSDateComponents *dueDate = [calendar components:NSCalendarUnitYear | NSCalendarUnitMonth | NSCalendarUnitDay fromDate:_datePicker.dateValue];
        dueDate.calendar = calendar;
        if (_timeCheckbox.state == NSControlStateValueOn) {
            NSDateComponents *time = [calendar components:NSCalendarUnitHour | NSCalendarUnitMinute fromDate:_timePicker.dateValue];
            dueDate.timeZone = [NSTimeZone localTimeZone];
            dueDate.hour = time.hour;
            dueDate.minute = time.minute;
            NSDate *alarmDate = [calendar dateFromComponents:dueDate];
            [reminder addAlarm:[EKAlarm alarmWithAbsoluteDate:alarmDate]];
        }
        reminder.dueDateComponents = dueDate;
    }
    // Commit reminder
    NSError *error = nil;
    BOOL saved = [self.ec saveNewReminder:reminder undoManager:self.reminderUndoManager error:&error];
    if (saved == NO && error != nil) {
        [[NSAlert alertWithError:error] runModal];
    }
    else {
        [self.enclosingPopover close];
    }
}

- (void)updateDateControls
{
    _datePicker.hidden = _dateCheckbox.state == NSControlStateValueOff;
    _timePicker.hidden = _timeCheckbox.state == NSControlStateValueOff;
}

- (void)cancelOperation:(id)sender
{
    // User hit 'esc' or pressed Cancel button.
    [self.enclosingPopover close];
}


- (void)listPopupChanged:(id)sender
{
    
}

- (void)controlTextDidChange:(NSNotification *)obj
{
    // Enable the Save button if the title is non-whitespace.
    NSString *trimmedTitle = [_title.stringValue stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    _saveButton.enabled = ![trimmedTitle isEqualToString:@""];
}

- (void)dateCheckboxClicked:(id)sender
{
    if(_dateCheckbox.state == NSControlStateValueOff) {
        _timeCheckbox.state = NSControlStateValueOff;
    }
    [self updateDateControls];
}

- (void)timeCheckboxClicked:(id)sender
{
    if(_timeCheckbox.state == NSControlStateValueOn) {
        _dateCheckbox.state = NSControlStateValueOn;
    }
    [self updateDateControls];
}
@end
