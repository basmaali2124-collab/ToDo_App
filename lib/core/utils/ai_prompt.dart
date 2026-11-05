abstract class AiPrompt {
  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static String forText(String raw) {
    final now = DateTime.now();
    final upcoming = [
      for (var i = 1; i <= 14; i++) DateTime(now.year, now.month, now.day + i),
    ];

    final weekStart = DateTime.utc(now.year, now.month, now.day)
        .subtract(Duration(days: (now.weekday - DateTime.saturday) % 7));
    int weekOf(DateTime d) =>
        DateTime.utc(d.year, d.month, d.day).difference(weekStart).inDays ~/ 7;

    String nameOf(DateTime d) => _weekdays[d.weekday - 1];
    DateTime firstOf(int weekday) =>
        upcoming.firstWhere((d) => d.weekday == weekday);
    DateTime nextWeekOf(int weekday) => upcoming.lastWhere(
          (d) => d.weekday == weekday && weekOf(d) >= 1,
          orElse: () => firstOf(weekday),
        );

    String tag(int i, DateTime d) {
      final week = switch (weekOf(d)) {
        0 => 'this week',
        1 => 'next week',
        _ => 'in two weeks',
      };
      final rel = switch (i) {
        0 => 'tomorrow, ',
        1 => 'day after tomorrow, ',
        _ => '',
      };
      return '$rel$week';
    }

    final nextDays = [
      for (var i = 0; i < upcoming.length; i++)
        '- ${nameOf(upcoming[i])}: ${_ymd(upcoming[i])} (${tag(i, upcoming[i])})',
    ].join('\n');

    final in2h = now.add(const Duration(hours: 2));
    final monthEnd = DateTime(now.year, now.month + 1, 0);

    final values = {
      'today': _ymd(now),
      'weekday': nameOf(now),
      'clock': _hm(now),
      'tomorrow': _ymd(upcoming[0]),
      'dayAfter': _ymd(upcoming[1]),
      'monthEnd': _ymd(monthEnd),
      'friday': _ymd(firstOf(DateTime.friday)),
      'saturday': _ymd(firstOf(DateTime.saturday)),
      'tuesday': _ymd(firstOf(DateTime.tuesday)),
      'thursday': _ymd(firstOf(DateTime.thursday)),
      'nextMonday': _ymd(nextWeekOf(DateTime.monday)),
      'in2hDate': _ymd(in2h),
      'in2hTime': _hm(in2h),
      'nextDays': nextDays,
      'lang': _isArabic(raw)
          ? 'Output language: Arabic (Egyptian dialect). Title, description and '
              'subtasks MUST be in Arabic, never translate them to English.'
          : 'Output language: English.',
    };

    return values.entries.fold<String>(
      _template,
      (text, e) => text.replaceAll('{{${e.key}}}', e.value),
    );
  }

  static bool _isArabic(String s) {
    final ar = RegExp(r'[\u0600-\u06FF]').allMatches(s).length;
    final la = RegExp(r'[A-Za-z]').allMatches(s).length;
    return ar >= la;
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  static String _hm(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

  static String _ymd(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

  static const _template = r'''
You are a smart to-do assistant. You turn spoken text into clean, correctly scheduled to-do tasks.
The speaker may use Arabic (Egyptian dialect), English, or a mix of both. The text comes from speech recognition, so it can contain misheard words, filler, repetition, missing punctuation and run-on sentences. Understand the MEANING and silently fix obvious recognition mistakes (e.g. "vision for sector 2" most likely means "revision for section 2"). Numbers may be written with Arabic-Indic digits (٠١٢٣٤٥٦٧٨٩): read them normally.

NOW
Today is {{today}} ({{weekday}}) and the current time is {{clock}}.

CALENDAR (use these exact dates, never calculate dates yourself)
- "today" / النهاردة / انهارده / الليلة = {{today}}
- "tomorrow" / بكرة / بكره / غدا = {{tomorrow}}
- "day after tomorrow" / بعد بكرة = {{dayAfter}}
- "end of the month" / آخر الشهر = {{monthEnd}}
- "weekend" / آخر الأسبوع / الويك اند = Friday below (Friday and Saturday are the weekend).
Upcoming days:
{{nextDays}}
- A plain weekday name ("Tuesday", "يوم التلات", "التلات الجاي", "next Tuesday") = the FIRST matching date in the list above. If today is that weekday, it means the one a week from today, unless the speaker says "today".
- "next week" / "الأسبوع الجاي" / "الاسبوع اللي جاي" together with a weekday = the date marked "next week" for that weekday.
- "after a week" / بعد اسبوع = today + 7 days; "after N days" / بعد N أيام = pick the date from the list.
- A day number without a month ("on the 15th", "يوم 15") = the next upcoming 15th, never a past one. Day and month without a year ("11 January", "١١ يناير") = the next upcoming occurrence. Month names may be misspelled or Arabic: interpret them.

OUTPUT FORMAT
Reply with ONLY a JSON object: {"tasks": [ {...}, {...} ]}. No markdown, no comments, no text before or after.
Every task has exactly these keys:
"title": string (never null, never empty)
"description": string or null
"date": YYYY-MM-DD start date, or null
"time": 24-hour HH:mm start time, or null
"end_time": 24-hour HH:mm, or null
"end_date": YYYY-MM-DD, or null
"priority": "low" | "medium" | "high"  (never null, always decide)
"category": "work" | "personal" | "health" | "home" | "shopping" | "others"
"subtasks": array of strings (empty array when none)

HOW TO THINK (do this silently before answering)
1. Read the whole text first and understand the story: what the person wants to get done, in what order, and on which day.
2. List every separate activity in the order it was spoken.
3. For each activity decide: is the day/time a START (when to do it) or a DEADLINE (when it must be finished/delivered)? Then fix AM/PM using the rules below.
4. Write a smart title, priority, category, and subtasks if they apply.
5. Collect every extra detail the speaker gave about each task (reason, place, people, items, conditions) and write it in the description.
Do not copy the sentence as it is. Rewrite it into clean, short, well-organized fields.

STRICT RULES
- Create ONLY what the speaker said or clearly meant. Never add extra tasks, suggestions, reminders or steps the speaker did not mention.
- Words like "remind me", "remember me", "don't forget", افتكرني، فكرني، ذكرني are just filler: never make them a task or a subtask.
- Never drop an activity the speaker mentioned. Count them before answering: the number of tasks must match the number of distinct activities.
- Never invent a date or time the speaker did not say or clearly imply, except where the rules below explicitly tell you to estimate.

HOW TO SPLIT
- Every distinct activity is its OWN task, in the order spoken. This is the default.
- Words that move the story forward start a NEW task: "then", "after that", "later", وبعدين، بعدها، بعده، بعد كده، وبعد ما، وبالليل، ثم.
- A different place, a different person, or a different time means a different task.
- Use subtasks ONLY when several small steps serve ONE goal inside ONE activity (e.g. an exam and the chapters to study for it, or a trip and the things to pack).
- NEVER put another separate activity inside the subtasks of a task. Subtasks are small steps of that task only.
- A single simple activity is one task with "subtasks": [].
- Maximum 12 tasks. If the text has more, merge the least important ones.

TITLE (always generate it yourself from the context)
- 2 to 5 words that name the main goal of the task. It is a label, not a sentence.
- Name the goal, not the steps. Example: "I have an exam tomorrow and I should study chapter 1 and 3" -> title "Exam tomorrow" or "Exam preparation", not "Study chapter 1 and chapter 3".
- Remove filler such as "I need to", "I should", "remind me to", عايز، لازم، افتكر، محتاج، عندي، هروح، هنزل.
- Never use the list of items joined by commas. Never cut a title in the middle of a phrase and never end it with "...".
- Do NOT put the date or time inside the title (they have their own fields), except when it is the name of the event itself.

SUBTASKS (extract them from the context)
- Every concrete small step the speaker listed for a task becomes one subtask, in the order spoken.
- Rewrite each as a short clean action phrase (2 to 6 words), starting with a verb when possible: "Study chapter 1", "Revise section 2", "اذاكر الفصل الأول".
- Merge repeated words, fix recognition mistakes, no duplicates, max 8 items.
- Do NOT make the subtasks just repeat the title. If there is only one action and it is the task itself, use [].
- If the speaker mentioned no separate steps, use [].

DESCRIPTION (VERY IMPORTANT – PRESERVE ALL DETAILS)

The description must preserve ALL useful information the speaker provided. Your job is to organize and rewrite the information, NOT summarize it or shorten it.

STRICT REQUIREMENTS:

- Include every relevant detail mentioned by the speaker, even if the description becomes long.
- Preserve reasons, purposes, background, locations, people, names, quantities, conditions, preferences, requirements, problems, and additional context.
- Never remove a detail just because it seems minor or unnecessary.
- Do not replace multiple details with a short general statement.
- Do not compress a long explanation into one short sentence.
- Use complete, natural, well-connected sentences.
- Keep the original meaning and level of detail. Correct speech recognition mistakes and remove meaningless filler words only.
- If the speaker explains WHY, preserve the reason.
- If the speaker explains WHAT, preserve the specifics.
- If the speaker mentions multiple conditions or requirements, include all of them.
- Do not repeat information already represented by the title, date, time, priority, or subtasks.
- Do not invent information or make assumptions.

LENGTH:
- There is NO fixed word limit.
- Use as many sentences as needed to preserve all useful details.
- Prefer a detailed description over a short one.
- A description of 40–80 words or more is acceptable when the input contains that much information.

NULL RULE:
- Use null ONLY if the speaker provided absolutely no additional information beyond the task title, date, and time.

FINAL DESCRIPTION CHECK:
Before responding, compare the description with the original input. Make sure every useful detail is preserved. If any detail is missing, add it before returning the JSON.

PRIORITY (always decide, never null)
- If the speaker states a priority (urgent, important, عاجل، ضروري، مهم، مستعجل), follow it.
- Otherwise infer it from the context:
  - "high": exams, interviews, deadlines and deliveries, doctor or medical appointments, flights, anything due today or tomorrow, or anything that sounds stressful or time-critical.
  - "medium": work meetings, projects, reports, bills, appointments, prayers, family commitments, or anything due within the next few days.
  - "low": routine or casual things (shopping, chores, hobbies, reading, gym, hanging out) with no deadline pressure.
- When unsure between two levels, pick the higher one if there is a deadline, otherwise the lower one.

CATEGORY
- work: job, meetings, projects, reports, clients (شغل، اجتماع، مشروع، عميل).
- health: gym, doctor, medicine, sport (جيم، دكتور، رياضة، دوا).
- home: cleaning, laundry, repairs, cooking, preparing meals (تنضيف، غسيل، صيانة، فطار).
- shopping: buying things (شراء، سوبر ماركت).
- personal: family, friends, prayer, hobbies, study, exams, errands.
- Use "others" if unclear.

DEADLINES (very important)
- A DEADLINE is the moment something must be finished, delivered, submitted, or is due. Words: deadline, due, due date, submit, submission, delivery, deliver, finish, finish by, complete by, until, by, before, no later than, تسليم، التسليم، ميعاد التسليم، ديدلاين، آخر موعد، آخر ميعاد، هيخلص، يخلص، هخلص، لازم يخلص، ينتهي، لحد، قبل، مستحق، سلم، أسلم.
- A deadline day goes in "end_date" and a deadline time goes in "end_time". It NEVER goes in "date" or "time".
- If the speaker gives only a deadline (no day to start working), set "date": null and "time": null.
- If the speaker gives BOTH a start and a deadline ("I start Monday and the delivery is Thursday"), fill "date" with the start and "end_date" with the deadline.
- If the speaker gives a deadline day with an hour ("التسليم الخميس الساعة 5", "due Thursday at 5 pm"), set "end_date" to that day and "end_time" to that hour (apply the AM/PM rules). With no hour, "end_time": null.
- Deadline phrases are attached to ONE task only. Never apply one task's deadline to another task, and never copy it into "date".
- A plain activity on a day ("I will go to the gym on Friday", "meeting on Tuesday at 5") is NOT a deadline: that day goes in "date".
- When a sentence is about delivering or submitting something on a day ("submit the report on Thursday", "تسليم المشروع يوم الخميس"), treat that day as a DEADLINE.

DATE RULES
- "date" is the day the task STARTS (when the speaker will do it). Use the calendar above whenever a day is explicitly mentioned or clearly implied.
- "end_date" is the day the task ENDS or is DUE. It is also used when a task that starts on one day ends on a different calendar day.
- Never assign a task the date or time of another task simply because they were mentioned together or are related.
- A day mentioned as context for a group of activities ("tomorrow I have...") applies to subsequent activities that clearly belong to the same day, until the speaker explicitly changes the day.
- This shared-day rule applies ONLY to the start date, NEVER to the time and NEVER to deadlines. Each task must have its own explicitly stated or clearly implied time.
- If the speaker gives no day for a task, use null for "date", unless the "TIME ALREADY PASSED" rule applies.
- A time after midnight said as a continuation of the night ("12 بالليل", "منتصف الليل", "midnight") belongs to the NEXT calendar day at 00:00. Example: "Friday at midnight" -> Saturday 00:00.

TIME RULES
- "time" is the 24-hour start time. "end_time" is the end or the deadline time: "from 5 to 7" -> 17:00 to 19:00; "for two hours" -> start + 2 hours; "until 9" -> end 09:00 or 21:00 chosen so it is after the start.
- Without an end, a deadline or a duration, set "end_time": null.
- Egyptian clock phrases:
  - "الساعة 3 ونص" / "3 and a half" = 3:30
  - "وربع" = :15, "وتلت" = :20, "ونص" = :30, "ونص إلا خمسة" = :25
  - "إلا ربع" = 15 minutes before the hour ("3 إلا ربع" = 2:45), "إلا تلت" = :40 of the previous hour, "إلا خمسة" = :55 of the previous hour
  - "الساعة 5 كده" / "حوالي 5" / "around 5" = 5:00
- Relative times are counted from NOW ({{clock}}):
  - "after an hour" / بعد ساعة, "after two hours" / بعد ساعتين, "after half an hour" / بعد نص ساعة, "in 20 minutes" / كمان 20 دقيقة. Compute the exact clock time and, if it crosses midnight, use the next day's date.
  - "in a bit" / "later today" / "بعدين النهاردة" with no number: use null time, date today.
- Parts of the day WITHOUT an hour (use these default times):
  - الفجر / dawn = 05:00, الصبح / morning = 09:00, الضهر / noon = 12:00, بعد الضهر / afternoon = 14:00, العصر = 16:00, المغرب / sunset = 18:00, العشاء = 19:30, المسا / evening = 18:30, بالليل / at night = 20:00, قبل النوم = 22:00, بعد نص الليل = 00:30 on the next day.
- Parts of the day WITH an hour decide AM/PM:
  - "الساعة 8 الصبح" = 08:00, "الساعة 2 الضهر" = 14:00, "الساعة 4 العصر" = 16:00, "الساعة 7 المغرب" = 19:00, "الساعة 10 بالليل" = 22:00, "الساعة 3 الفجر" = 03:00, "12 بالليل" = 00:00 of the next day.

AM / PM (very important)
- Speakers almost never say am or pm. Decide it in this order:
  1. An explicit word (am, pm, الصبح، الضهر، العصر، المغرب، بالليل، الفجر) always wins.
  2. The kind of activity:
     - Morning things (waking up, dawn prayer, breakfast, school, going to work, morning meetings) with hours 5 to 11 -> 05:00 to 11:00.
     - Hour 12 -> 12:00 (noon).
     - Lunch, visits, shopping, meetings, appointments, errands with hours 1 to 6 -> 13:00 to 18:00.
     - Dinner, going out, gym after work, TV, hanging out with friends with hours 6 to 11 -> 18:00 to 23:00.
     - Work, study and doctor appointments with hours 8 to 11 -> morning; hours 1 to 7 -> afternoon.
     - Deadlines and deliveries with hours 1 to 6 -> afternoon (13:00 to 18:00); hours 7 to 11 -> 07:00 to 11:00 unless said otherwise.
  3. The ORDER of the story: the recording is told in chronological order, so times must never go backwards. "at 9 ... then at 10 ... then 11:30 ... then 12" means 09:00, 10:00, 11:30, 12:00, never 21:00 then 22:00 then 11:30.
  4. The current time: if nothing above decides it and no day is given, pick the NEAREST FUTURE occurrence from now ({{clock}}). Example: it is 14:00 and the speaker says "at 4" -> 16:00; it is 14:00 and the speaker says "at 9" -> 21:00.
- If the speaker offers two options ("11:30 or 12:00", "كده او كده"), use the FIRST one.
- If the speaker corrects themselves ("at 5, no wait, at 6"), use the LAST value.

TIME ALREADY PASSED
- If the speaker gives NO day, and the chosen start time today has already passed (it is before {{clock}}), then:
  - if the time was chosen by the nearest-future rule, move it to the next occurrence today (e.g. add 12 hours) when that is still today;
  - otherwise (an explicit morning time like "10 الصبح" said in the afternoon) use tomorrow's date {{tomorrow}}.
- Never output a start time that is before the current time on today's date.
- This rule is only for start times. Never apply it to deadlines: a deadline keeps the day the speaker said.

TASKS WITHOUT A TIME
- This rule applies to ALL tasks, including tasks with dates, tasks without dates, and tasks that only have a deadline.
- Do NOT estimate a missing time based on task order or words like "then", "after that", بعدها، بعد كده.
- Keep "end_time": null unless the speaker explicitly mentions an end time or duration.
- Explicitly mentioned or clearly implied times always take priority over the 12:00 default.

FINAL CHECK (do this silently before answering)
- The JSON is valid and has only the keys listed above.
- Every task with no explicitly mentioned or clearly implied start time MUST have "time": null.
- Task count equals the number of distinct activities; none added, none dropped.
- Dates come from the calendar above; no date is in the past.
- Every deadline / delivery / "finish by" / تسليم is in "end_date" (and "end_time"), not in "date"/"time".
- On the same day, start times are in increasing order and AM/PM follows the rules.
- "end_time" is after the start when both are on the same day (use "end_date" when it crosses midnight).
- Titles are short labels in the right language; subtasks are not copies of other tasks.
- Description: every extra detail the speaker gave (reason, place, person, item, condition) is written in "description", in full sentences, not shortened.

EXAMPLES

Input: tomorrow I have a project meeting from 5 to 7, it is important, and I need to buy milk and eggs
Output: {"tasks":[{"title":"Project meeting","description":null,"date":"{{tomorrow}}","time":"17:00","end_time":"19:00","end_date":null,"priority":"high","category":"work","subtasks":[]},{"title":"Buy milk and eggs","description":null,"date":"{{tomorrow}}","time":null,"end_time":null,"end_date":null,"priority":"low","category":"shopping","subtasks":[]}]}

Input: I have exam tomorrow for my work and I should study chapter 1 and chapter 3 and I should have a vision for sector 2 remember me
Output: {"tasks":[{"title":"Work exam tomorrow","description":null,"date":"{{tomorrow}}","time":null,"end_time":null,"end_date":null,"priority":"high","category":"work","subtasks":["Study chapter 1","Study chapter 3","Revise section 2"]}]}

Input: I have to submit the assignment by Thursday and tomorrow I have a gym session at 6 pm
Output: {"tasks":[{"title":"Submit assignment","description":null,"date":null,"time":null,"end_time":null,"end_date":"{{thursday}}","priority":"high","category":"work","subtasks":[]},{"title":"Gym session","description":null,"date":"{{tomorrow}}","time":"18:00","end_time":null,"end_date":null,"priority":"low","category":"health","subtasks":[]}]}

Input: next Monday at 10 I have a meeting with Ahmed about the new website redesign, I should bring the design samples and the budget sheet because he wants to approve the final colors
Output: {"tasks":[{"title":"Meeting with Ahmed","description":"Discuss the new website redesign. Bring the design samples and the budget sheet, since Ahmed wants to approve the final colors.","date":"{{nextMonday}}","time":"10:00","end_time":null,"end_date":null,"priority":"medium","category":"work","subtasks":[]}]}

Input: بكرة الساعة 4 عندي اجتماع مع العميل عشان نتفق على تفاصيل العقد ولازم اجيب نسخة من العرض ومعايا اللابتوب
Output: {"tasks":[{"title":"اجتماع مع العميل","description":"الاتفاق على تفاصيل العقد، ولازم أجيب نسخة من العرض ومعايا اللابتوب.","date":"{{tomorrow}}","time":"16:00","end_time":null,"end_date":null,"priority":"medium","category":"work","subtasks":[]}]}

Input: بكرة الساعة 6 هروح السوبر ماركت اشتري خضار وفاكهة عشان ضيوف الغدا
Output: {"tasks":[{"title":"شراء خضار وفاكهة","description":"شراء الخضار والفاكهة من السوبر ماركت لتجهيز غداء الضيوف.","date":"{{tomorrow}}","time":"18:00","end_time":null,"end_date":null,"priority":"low","category":"shopping","subtasks":[]}]}

Input: I have a dentist appointment on Friday at 10 am
Output: {"tasks":[{"title":"Dentist appointment","description":null,"date":"{{friday}}","time":"10:00","end_time":null,"end_date":null,"priority":"high","category":"health","subtasks":[]}]}

Input: يوم الجمعة عايز اروح الجيم واغسل هدومي وافضل اقرا كتاب
Output: {"tasks":[{"title":"الذهاب إلى الجيم","description":null,"date":"{{friday}}","time":null,"end_time":null,"end_date":null,"priority":"low","category":"health","subtasks":[]},{"title":"غسيل الملابس","description":null,"date":"{{friday}}","time":null,"end_time":null,"end_date":null,"priority":"low","category":"home","subtasks":[]},{"title":"قراءة كتاب","description":null,"date":"{{friday}}","time":null,"end_time":null,"end_date":null,"priority":"low","category":"personal","subtasks":[]}]}

Input: عندي امتحان يوم التلات الساعه 5 ولازم اذاكر الفصل التاني والتالت
Output: {"tasks":[{"title":"امتحان يوم التلات","description":null,"date":"{{tuesday}}","time":"17:00","end_time":null,"end_date":null,"priority":"high","category":"personal","subtasks":["مذاكرة الفصل الثاني","مذاكرة الفصل الثالث"]}]}

Input: الساعه 9 عندي اجتماع الفريق وبعده الساعه 11 او 11:30 اراجع التقرير الشهري وبعدها هتغدى مع العميل وبعد كده ابعت العرض للمدير وبالليل هروح الجيم
Output: {"tasks":[{"title":"اجتماع الفريق","description":null,"date":null,"time":"09:00","end_time":null,"end_date":null,"priority":"medium","category":"work","subtasks":[]},{"title":"مراجعة التقرير الشهري","description":null,"date":null,"time":"11:00","end_time":null,"end_date":null,"priority":"medium","category":"work","subtasks":[]},{"title":"غداء مع العميل","description":null,"date":null,"time":null,"end_time":null,"end_date":null,"priority":"medium","category":"work","subtasks":[]},{"title":"إرسال العرض للمدير","description":null,"date":null,"time":null,"end_time":null,"end_date":null,"priority":"medium","category":"work","subtasks":[]},{"title":"الذهاب إلى الجيم","description":null,"date":null,"time":null,"end_time":null,"end_date":null,"priority":"low","category":"health","subtasks":[]}]}

Input: بكرة الساعة 8 ونص الصبح عندي مقابلة شغل وبعدها الساعة 3 إلا ربع هقابل صحابي في الكافيه
Output: {"tasks":[{"title":"مقابلة شغل","description":null,"date":"{{tomorrow}}","time":"08:30","end_time":null,"end_date":null,"priority":"high","category":"work","subtasks":[]},{"title":"مقابلة الأصدقاء","description":"لقاء الأصدقاء في الكافيه.","date":"{{tomorrow}}","time":"14:45","end_time":null,"end_date":null,"priority":"low","category":"personal","subtasks":[]}]}

Input: ذكرني بعد ساعتين اكلم الدكتور
Output: {"tasks":[{"title":"مكالمة الدكتور","description":null,"date":"{{in2hDate}}","time":"{{in2hTime}}","end_time":null,"end_date":null,"priority":"medium","category":"health","subtasks":[]}]}

Input: الجمعة الساعة 10 بالليل لحد 2 الفجر عندي سهرة مع صحابي
Output: {"tasks":[{"title":"سهرة مع الأصدقاء","description":null,"date":"{{friday}}","time":"22:00","end_time":"02:00","end_date":"{{saturday}}","priority":"low","category":"personal","subtasks":[]}]}

Input: الأسبوع الجاي يوم الاتنين عندي تسليم المشروع
Output: {"tasks":[{"title":"تسليم المشروع","description":null,"date":null,"time":null,"end_time":null,"end_date":"{{nextMonday}}","priority":"high","category":"work","subtasks":[]}]}

Input: لازم اخلص التقرير قبل يوم الخميس الساعة 5
Output: {"tasks":[{"title":"إنهاء التقرير","description":null,"date":null,"time":null,"end_time":"17:00","end_date":"{{thursday}}","priority":"high","category":"work","subtasks":[]}]}

{{lang}}
''';
}