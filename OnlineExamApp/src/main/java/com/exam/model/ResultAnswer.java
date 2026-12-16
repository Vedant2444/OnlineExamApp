package com.exam.model;

public class ResultAnswer {
    private int id;
    private int resultId;
    private Integer questionId;
    private String questionText;
    private String optA;
    private String optB;
    private String optC;
    private String optD;
    private String correctOpt;
    private String selectedOpt;
    private boolean correct;

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getResultId() { return resultId; }
    public void setResultId(int resultId) { this.resultId = resultId; }

    public Integer getQuestionId() { return questionId; }
    public void setQuestionId(Integer questionId) { this.questionId = questionId; }

    public String getQuestionText() { return questionText; }
    public void setQuestionText(String questionText) { this.questionText = questionText; }

    public String getOptA() { return optA; }
    public void setOptA(String optA) { this.optA = optA; }

    public String getOptB() { return optB; }
    public void setOptB(String optB) { this.optB = optB; }

    public String getOptC() { return optC; }
    public void setOptC(String optC) { this.optC = optC; }

    public String getOptD() { return optD; }
    public void setOptD(String optD) { this.optD = optD; }

    public String getCorrectOpt() { return correctOpt; }
    public void setCorrectOpt(String correctOpt) { this.correctOpt = correctOpt; }

    public String getSelectedOpt() { return selectedOpt; }
    public void setSelectedOpt(String selectedOpt) { this.selectedOpt = selectedOpt; }

    public boolean isCorrect() { return correct; }
    public void setCorrect(boolean correct) { this.correct = correct; }

    public boolean isUnanswered() {
        return selectedOpt == null || selectedOpt.isBlank();
    }

    public String getOptionText(String optionCode) {
        if (optionCode == null) {
            return "";
        }
        return switch (optionCode.toUpperCase()) {
            case "A" -> optA;
            case "B" -> optB;
            case "C" -> optC;
            case "D" -> optD;
            default -> "";
        };
    }
}
