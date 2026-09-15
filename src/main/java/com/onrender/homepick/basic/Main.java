package com.onrender.homepick.basic;

// 객체 생성 및 사용
public class Main{
    public static void main(String[] args){
        // new 키워드로 Car 객체 생성
        Car myCar = new Car("소나타", 100);

        // 출력 : 소나타
        // 객체.속성
        // 객체.매서드()
        System.out.println(myCar.getModel()); // 输出: 소나타
        System.out.println(myCar.getSpeed()); // 输出: 100
    }
}