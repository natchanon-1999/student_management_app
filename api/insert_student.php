<?php
header("Access-Control-Allow-Origin: *");
include 'db.php';

$name = $_POST['name'];
$email = $_POST['email'];
$phone = $_POST['phone'];
$department = $_POST['department'];

$imageName = time() . "_" . $_FILES['image']['name'];
$tmp = $_FILES['image']['tmp_name'];

$path = "../images/" . $imageName;

if(move_uploaded_file($tmp, $path)){
    $conn->query("INSERT INTO students (name,email,phone,department,image)
    VALUES ('$name','$email','$phone','$department','$imageName')");

    echo json_encode(["status"=>"success"]);
} else {
    echo json_encode(["status"=>"error"]);
}
?>