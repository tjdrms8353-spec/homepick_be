package com.onrender.homepick.th;

public class Ex02Dto_ {
    // 필드
    private String name;

    // 기본생성자 함수 -> @NoArgsConstructor
    // 생성자 함수(return 없음, 클래스 이름과 동일)
    public Ex02Dto_(String name) {
        this.name = name;
    }

    // 타임리프의 ${user.name} 접근을 위해 Getter 필수
    // 모든 필드를 매개변수로 하는생성자 -> @AllArgsConstructor
    // 매서드(getter(읽기전용), setter(설정))
    public String getName() {
        return name;
    }
}