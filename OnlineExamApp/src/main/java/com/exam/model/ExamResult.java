package com.exam.model;

import java.sql.Timestamp;

public class ExamResult {
    private int id;
    private int studentId;
    private String studentName;
    private String studentEmail;
    private int examId;
    private String examTitle;
    private int score;
    private int totalQuestions;
    private int correctCount;
    private int wrongCount;
    private int unansweredCount;
    private int passingPercentage;
    private int durationMinutes;
    private int timeTakenSeconds;
    private boolean timedOut;
    private Timestamp examDate;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getStudentId() { return studentId; }
    public void setStudentId(int studentId) { this.studentId = studentId; }

    public String getStudentName() { return studentName; }
    public void setStudentName(String studentName) { this.studentName = studentName; }

    public String getStudentEmail() { return studentEmail; }
    public void setStudentEmail(String studentEmail) { this.studentEmail = studentEmail; }

    public int getExamId() { return examId; }
    public void setExamId(int examId) { this.examId = examId; }

    public String getExamTitle() { return examTitle; }
    public void setExamTitle(String examTitle) { this.examTitle = examTitle; }

    public int getScore() { return score; }
    public void setScore(int score) { this.score = score; }

    public int getTotalQuestions() { return totalQuestions; }
    public void setTotalQuestions(int totalQuestions) { this.totalQuestions = totalQuestions; }

    public int getCorrectCount() { return correctCount; }
    public void setCorrectCount(int correctCount) { this.correctCount = correctCount; }

    public int getWrongCount() { return wrongCount; }
    public void setWrongCount(int wrongCount) { this.wrongCount = wrongCount; }

    public int getUnansweredCount() { return unansweredCount; }
    public void setUnansweredCount(int unansweredCount) { this.unansweredCount = unansweredCount; }

    public int getPassingPercentage() { return passingPercentage; }
    public void setPassingPercentage(int passingPercentage) { this.passingPercentage = passingPercentage; }

    public int getDurationMinutes() { return durationMinutes; }
    public void setDurationMinutes(int durationMinutes) { this.durationMinutes = durationMinutes; }

    public int getTimeTakenSeconds() { return timeTakenSeconds; }
    public void setTimeTakenSeconds(int timeTakenSeconds) { this.timeTakenSeconds = timeTakenSeconds; }

    public boolean isTimedOut() { return timedOut; }
    public void setTimedOut(boolean timedOut) { this.timedOut = timedOut; }

    public Timestamp getExamDate() { return examDate; }
    public void setExamDate(Timestamp examDate) { this.examDate = examDate; }

    public double getPercentage() {
        return totalQuestions > 0 ? (score * 100.0) / totalQuestions : 0.0;
    }

    public int getAttemptedCount() {
        return correctCount + wrongCount;
    }

    public double getAccuracyOfAttempted() {
        int attempted = getAttemptedCount();
        return attempted > 0 ? (correctCount * 100.0) / attempted : 0.0;
    }

    public boolean isPassed() {
        return getPercentage() >= passingPercentage;
    }
}
