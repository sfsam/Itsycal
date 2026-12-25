//
//  ReminderViewController.h
//  Itsycal
//
//  Created by Jan Perna Monnerjan on 04.12.26.
//  Copyright © 2026 mowglii.com. All rights reserved.
//

#import <Cocoa/Cocoa.h>

@class EventCenter;

@interface ReminderViewController : NSViewController <NSTextFieldDelegate>

@property (nonatomic, weak) EventCenter *ec;
@property (nonatomic, weak) NSPopover *enclosingPopover;
@property (nonatomic, weak) NSCalendar *cal;
@property (nonatomic) NSDate *calSelectedDate;
@property (nonatomic, weak) NSUndoManager *reminderUndoManager;

@end
