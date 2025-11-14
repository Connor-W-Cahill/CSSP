import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
    static targets = ["countdown"];

    connect() {
        console.log("Connected to countdown controller");

        this.secondsUntilEnd = this.countdownTarget.dataset.secondsUntilEndValue;

        const now = new Date().getTime();
        this.endTime = new Date(now + this.secondsUntilEnd * 1000);

        this.countdown = setInterval(this.countdown.bind(this), 1000);
    }

    countdown() {
        const now = new Date();
        const secondsRemaining = (this.endTime - now) / 1000;

        if (secondsRemaining <= 0) {
            clearInterval(this.countdown);
            this.countdownTarget.innerHTML = "waiting";
            return;
        }

        const secondsPerDay = 86400;
        const secondsPerHour = 3600;
        const secondsPerMinute = 60;

        const hours = Math.floor((secondsRemaining % secondsPerDay) / secondsPerHour);
        const minutes = Math.floor((secondsRemaining % secondsPerHour) / secondsPerMinute);
        const seconds = Math.floor((secondsRemaining % secondsPerMinute));

        this.countdownTarget.innerHTML = `${hours}:${minutes}:${seconds}`;
    }
}