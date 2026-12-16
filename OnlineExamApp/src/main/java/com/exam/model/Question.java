package com.exam.model;

public class Question {
    private int id;
    private int examId;
    private String examTitle;
    private String question;
    private String opt_a;
    private String opt_b;
    private String opt_c;
    private String opt_d;
    private String correct_opt;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getExamId() { return examId; }
    public void setExamId(int examId) { this.examId = examId; }

    public String getExamTitle() { return examTitle; }
    public void setExamTitle(String examTitle) { this.examTitle = examTitle; }

    public String getQuestion() { return question; }
    public void setQuestion(String question) { this.question = question; }

    public String getOpt_a() { return opt_a; }
    public void setOpt_a(String opt_a) { this.opt_a = opt_a; }

    public String getOpt_b() { return opt_b; }
    public void setOpt_b(String opt_b) { this.opt_b = opt_b; }

    public String getOpt_c() { return opt_c; }
    public void setOpt_c(String opt_c) { this.opt_c = opt_c; }

    public String getOpt_d() { return opt_d; }
    public void setOpt_d(String opt_d) { this.opt_d = opt_d; }

    public String getCorrect_opt() { return correct_opt; }
    public void setCorrect_opt(String correct_opt) { this.correct_opt = correct_opt; }
}
