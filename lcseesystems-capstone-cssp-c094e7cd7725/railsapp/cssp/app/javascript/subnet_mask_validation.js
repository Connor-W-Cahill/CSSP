// Credit to ChatGPT

document.addEventListener("DOMContentLoaded", function () {
    document.addEventListener("input", function (event) {
        if (event.target.matches("#subnet_mask_input")) {
            validateSubnetMask(event.target.value);
        }
    });

    function validateSubnetMask(inputValue) {
        var errorMessage = document.getElementById("subnet_mask_error_message");

        var isValid = /^\d+$/.test(inputValue) && inputValue >= 16 && inputValue <= 28;

        if (isValid) {
            errorMessage.innerText = "";
        } else {
            errorMessage.innerText = "Subnet mask must be a number between 16 and 28.";
        }
    }
});



