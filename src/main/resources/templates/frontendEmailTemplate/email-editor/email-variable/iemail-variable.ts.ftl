import { formatDate } from "@angular/common";
import { Injectable } from "@angular/core";
import { NativeDateAdapter } from "@angular/material/core";

export interface IEmailVariable {
  id: number;
  propertyName: string;
  propertyType: string;
  defaultValue?: string;
  mergeType: string;
} 

export const PICK_FORMATS = {
	parse: { dateInput: { month: 'short', year: 'numeric', day: 'numeric' } },
	display: {
		dateInput: 'input',
		monthYearLabel: { year: 'numeric', month: 'short' },
		dateA11yLabel: { year: 'numeric', month: 'long', day: 'numeric' },
		monthYearA11yLabel: { year: 'numeric', month: 'long' }
	}
}

@Injectable()
export class PickDateAdapter extends NativeDateAdapter {
  static selectedDropDownValue: any;
  format(date: Date, displayFormat: Object): string {
    if (displayFormat === "input") {
      return formatDate(date, PickDateAdapter.selectedDropDownValue.replace(/D/g, 'd'), this.locale);
    } else {
      return date.toDateString();
    }
  }
}