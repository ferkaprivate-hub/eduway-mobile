# EduWay Teacher

The teachers' app (`uz.eduway.teacher`), Android and iPhone. Today: sign-in
with the phone and one-time password from the website's Teachers page, choosing
one's own password, and at a **course centre** the website's *My lessons*:

- **Home**: today's lessons, each with the way in to its register, and the
  groups the teacher teaches (`GET /my-lessons`).
- **A group**: its month of lessons as the website's attendance calendar, only
  the weekdays with lessons as columns; a square's colour says whether the
  register was taken and whether everyone came (`GET /courses/:id/calendar`).
- **A lesson**: the register (Present, Absent, Late, Excused, and a reason for
  anyone who did not come), saved whole (`PUT …/lessons/:sessionId/:date/attendance`);
  once taken, who came and who took it, with *Edit*. A lesson still to come is
  shown, not marked. Leaving a register half filled in asks first.

Taking attendance needs `myLessons.attendance` on the teacher's role; without
it the app shows the lessons and their students only. In a group billed by
lessons (Kunlik) a missed lesson shows whether it is still paid for; a teacher
never switches that (the owner's decision), staff do on the website.

Next: a private school teacher's timetable, journal and marks (a school teacher
sees a placeholder for now).

See the README at the root of the workspace for running, testing and building.
