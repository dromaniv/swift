# Tutoring Manager

iOS app for tutors to manage students, lessons, and finances.

## Features

- **Students:** Create, edit, archive students with default lesson settings
- **Lessons:** Track with 3 statuses (🔵 Planned, 🔴 Done, 🟢 Paid)
- **Finances:** Auto-calculated balances (Deposits - Done/Paid Lessons)
- **Reports:** Export CSV with year/month filters
- **UI:** Color-coded balances (🟢 positive, 🔴 negative), monthly navigation

## Usage

- **Add Student:** Tap `+` → Set defaults → Save
- **Add Lesson:** Select student → Menu (`⋯`) → Add Lesson
- **Add Deposit:** Select student → Menu → Add Deposit
- **Reports:** Reports tab → Select filters → Generate → Share

## Notes

- Cannot delete students with lessons
- Archived students hidden from main list
- Balance excludes Planned lessons
- CSV format: `Student;Date;Duration;Price;Status;Notes`

**Author:** Dmytro Romaniv 151958

