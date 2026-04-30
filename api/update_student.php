<?php
header("Access-Control-Allow-Origin: *");
include 'db.php';

$id = $_POST['id'];
$name = $_POST['name'];
$email = $_POST['email'];
$phone = $_POST['phone'];
$department = $_POST['department'];

if(isset($_FILES['image'])){
    $imageName = time() . "_" . $_FILES['image']['name'];
    move_uploaded_file($_FILES['image']['tmp_name'], "../images/".$imageName);

    $conn->query("UPDATE students SET 
        name='$name',
        email='$email',
        phone='$phone',
        department='$department',
        image='$imageName'
        WHERE id=$id
    ");
}else{
    $conn->query("UPDATE students SET 
        name='$name',
        email='$email',
        phone='$phone',
        department='$department'
        WHERE id=$id
    ");
}

echo json_encode(["status"=>"success"]);
?>