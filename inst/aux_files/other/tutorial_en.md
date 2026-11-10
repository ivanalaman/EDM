# TUTORIAL

Welcome to the question bank manager!

Please read this tutorial: it explains a few points that matter for using the manager well.

## Creating a question bank

This menu is for those who do not have a question bank yet and would like to start contributing their questions. In the first step, enter your full name and an acronym that will represent your bank. The acronym must have exactly three uppercase letters, so that all banks follow the same standard. If your acronym is already in use, an alert will ask you to choose another one.

In the second step, choose a _course_ and a _subject_ of that course. Avoid accents and special characters in the course and subject names, and follow the example given.

Then click the **CREATE BANK!** button to create your bank and all the files the application needs to recognize it. After that, close the application and start it again so that your bank is recognized.

## Creating a new course/subject

In this menu you can create new courses, or new subjects of a course that already exists. For the application to work properly, every time you create a new course, create at least one subject for it.

A new course or subject is created each time you click the **CREATE COURSE!** or **CREATE SUBJECT!** button, respectively. Again, to see a newly created course in the column used to create subjects, you must restart the application.

Course and subject names must be in lowercase letters. If a name has more than one word, separate the words with an *underscore* (\_). Avoid accents and special characters.

## Writing a question

Once you have created your question bank, you can start writing your first question.

This menu has two options: Interactive and Non-interactive.

1. Interactive
   * For those who do not know LaTeX. Follow the example given for each type of question; I tried to make it as intuitive as possible. After you fill in the fields and click the save button, a file named "myfile.Rnw" is saved in your system's default folder (usually the *Downloads* folder). Copy the file into your question bank and, if you wish, edit it, for example to fix accented characters. See https://github.com/ivanalaman/questionbankEDM for more details.

2. Non-interactive
   * For those who know some LaTeX. The source code of each type of question is shown; follow the example given. A file named "myfile.Rnw" is saved in your system's default folder (usually the *Downloads* folder). Copy the file into your question bank. See https://github.com/ivanalaman/questionbankEDM for more details.

Note that questions must follow a standard format: the one used by the [exams](https://cran.r-project.org/package=exams) package. So, although the application tries to make writing a question as easy as possible, we recommend the official website of the exams package, http://www.r-exams.org/, to learn more.

## Using the question bank

Now we are ready to use the application.

In the first column (from the left), edit the header of your exam or exercise sheet.

In the second column, choose how many exams or exercise sheets you want to generate. For example, if there are 10 students in my class, I will generate 10 files, one for each student. Next, choose the question bank(s) from which the questions of your exam will be taken. After choosing the bank(s), select the questions that will be part of your exam. To see a question before using it, click the **View** button in its row.

## Updating the question bank

The main goal of the application is for you to have a question bank with questions not only of your own but also from other teachers. So, to update your bank with questions from other teachers, open the *Update question bank!* menu and click the *Update* button.

At the moment there is no selection by country, course or subject: updating the question bank downloads all the files on the server.

## Other recommendations

Avoid copying a question from another bank into yours: that would duplicate questions, which is not the idea. If something is wrong with a question in a bank that is not yours, email the maintainer of that bank, listed in the **REGISTRATION.md** file of the https://github.com/ivanalaman/questionbankEDM repository.

Do as the author of the application: be **generous** and **share**. After adding some questions to your bank, send your compressed bank to iballaman@uesc.br. After the files are reviewed, your question bank will be added to the https://github.com/ivanalaman/questionbankEDM repository, so that other users can access and use your questions.

If you find a *bug* in the application and are not comfortable enough with programming to fix it, email iballaman@uesc.br describing the *bug* so that it can be fixed.
