# User guide

Welcome to the question bank manager!

Please read this guide: it explains a few points that matter for using the manager well. The work follows four steps, shown as cards on the home page: **create your bank**, **write questions**, **build the exam** and **grade** the offline exam. To go back to the home page from any screen, click **EDM** in the top left corner.

All your data (question banks, exam header and generated exams) is kept in the EDM data folder, shown at the bottom of the home page (by default, Documents/EDM). It is outside the package folder: reinstalling or updating EDM does not erase it.

## Question bank › Create bank

This menu is for those who do not have a question bank yet and would like to start contributing their questions. In the **You and your bank** card, choose your country and enter your full name and an acronym that will represent your bank. The acronym must have exactly three uppercase letters, so that all banks follow the same standard. If your acronym is already in use, an alert will ask you to choose another one.

In the **First course and subject** card, choose a _course_ and a _subject_ of that course, following the example given.

Then click the **Create bank** button. The application creates the bank folders and, when you close the message, reloads the page so that the new bank is already listed.

## Question bank › New course or subject

In this menu you can create new courses, or new subjects of a course that already exists. For the application to work properly, every time you create a course, create at least one subject for it.

Choose the country and the bank in the **New course** card and click **Create course**; for a subject, choose the course in the **New subject** card and click **Create subject**. The page is reloaded afterwards and the new course already appears in the list of courses.

Course and subject names must be in lowercase letters. If a name has more than one word, separate the words with an *underscore* (\_). Avoid accents and special characters.

## Question bank › Write questions

Once you have created your question bank, you can start writing your first question. There are two ways, in the tabs at the top of the page:

1. **Guided**
   * For those who do not know LaTeX. Choose the type of question in the tabs (open-ended – text, open-ended – numerical, single choice, multiple choice, association or cloze) and follow the example given. While something is missing, the **Save** button is disabled and what is missing is shown below it. When you save, a file named "myfile.Rnw" is downloaded to your system's default folder (usually the *Downloads* folder).

2. **LaTeX templates**
   * For those who know some LaTeX. The source code of each type of question is shown; edit it on the page and save it with the **Save** button (also as "myfile.Rnw").

In both cases, rename the file and copy it into the subject folder of your bank (questionbank/*country*/*ACRONYM*/*course*/*subject*/*type*/*level*). See https://github.com/ivanalaman/questionbankEDM for more details.

Questions must follow the standard format of the [exams](https://cran.r-project.org/package=exams) package. Although the application tries to make writing a question as easy as possible, we recommend the official website of the exams package, http://www.r-exams.org/, to learn more.

## Build exam

Now we are ready to use the application.

In the **Exam header** card, edit the header of your exam or exercise sheet. What you type is saved for next time.

In the **Questions** card, choose how many exams you want to generate. For example, if there are 10 students in the class, generate 10 exams, one for each student. Next, tick the question bank(s) and click the rows of the questions that will be part of the exam (the selected row is highlighted). To see a question before using it, click the **View** button in its row.

Finally, choose the format:

* **Generate PDF**: exams to print (requires LaTeX).
* **Generate XML (Moodle)**: to import into Moodle.
* **Offline exam (HTML)**: one HTML file per version, which students take on a computer without internet. Answers are saved in the browser as they are typed; at the end, the student sees the grade and gets a verification code (text, QR Code and .txt file). The answer key is saved as *exam_gabarito_<number>.json* and must **not** be sent to the students.
* **Download questions (ZIP)**: the .Rnw files of the chosen questions.

Generated files are saved in the *provas* folder, inside the data folder. If a question has a problem, the application shows which file failed, the error and how to fix it.

## Grade offline exams

Paste the students' verification codes (one per line), or load the .txt files or the CSV of a QR Code reader, and click **Grade**. Grades are recomputed with the answer key of the exam, which the application looks for in the *provas* folder (if it is somewhere else, load the .json file in the panel itself).

The grades table flags invalid codes, missing answer keys, repeated student IDs, on-screen grades that differ from the recomputed ones, and exits from the exam (switching window, minimizing, closing and reopening). Below it, every answer is shown question by question. To grade essays or adjust a grade, double-click the **Teacher's grade** column. Grades and answers can be downloaded as CSV for Excel.

## Question bank › Update banks (GitHub)

The main goal of the application is for you to have a question bank with questions not only of your own but also from other teachers. To update your bank with questions from other teachers, open this menu and click **Update**. An internet connection is needed.

At the moment there is no selection by country, course or subject: the update downloads all the files on the server.

## Settings

In the **Settings** menu (top right corner) you can change the **language** of the application (the choice is remembered next time), check for a new version in **Update app**, reload the page or close the application.

## Other recommendations

Avoid copying a question from another bank into yours: that would duplicate questions, which is not the idea. If something is wrong with a question in a bank that is not yours, email the maintainer of that bank, listed in the **REGISTRATION.md** file of the https://github.com/ivanalaman/questionbankEDM repository.

Do as the author of the application: be **generous** and **share**. After adding some questions to your bank, send your compressed bank to iballaman@uesc.br. After the files are reviewed, your question bank will be added to the https://github.com/ivanalaman/questionbankEDM repository, so that other users can access and use your questions.

If you find a *bug* in the application and are not comfortable enough with programming to fix it, email iballaman@uesc.br describing the *bug* so that it can be fixed.
