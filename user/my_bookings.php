<?php
/**
 * My Bookings - User
 * Classroom Resource Booking System
 */

require_once '../config/config.php';
requireLogin();

$conn = getDBConnection();
$user_id = $_SESSION['user_id'];

// Handle booking cancellation
if (isset($_GET['cancel']) && is_numeric($_GET['cancel'])) {
    $booking_id = intval($_GET['cancel']);
    
    // Only allow cancelling own bookings that are pending or approved
    $sql = "UPDATE bookings SET status = 'cancelled' 
            WHERE booking_id = ? AND user_id = ? AND status IN ('pending', 'approved')";
    $stmt = $conn->prepare($sql);
    $stmt->bind_param("ii", $booking_id, $user_id);
    
    if ($stmt->execute() && $stmt->affected_rows > 0) {
        setFlashMessage('Booking cancelled successfully.', 'success');
    } else {
        setFlashMessage('Failed to cancel booking.', 'error');
    }
    $stmt->close();
    
    redirect(SITE_URL . '/user/my_bookings.php');
}

// Get filter
$filter = isset($_GET['filter']) ? $_GET['filter'] : 'all';

// Ensure filter is sanitized to prevent SQL injection
$allowed_filters = ['all', 'pending', 'approved', 'rejected', 'cancelled'];
if (!in_array($filter, $allowed_filters)) {
    $filter = 'all';
}

// Debugging: Log the applied filter
error_log('Filter applied: ' . $filter);

// Build query based on filter
$where_clause = "WHERE b.user_id = ?";
if ($filter !== 'all') {
    $where_clause .= " AND b.status = '$filter'";
}

// Get user's bookings
$sql = "SELECT b.*, r.resource_name, r.resource_code, r.location
        FROM bookings b
        JOIN resources r ON b.resource_id = r.resource_id
        $where_clause
        ORDER BY b.booking_date DESC, b.start_time DESC";
$stmt = $conn->prepare($sql);
$stmt->bind_param("i", $user_id);
$stmt->execute();
$bookings = $stmt->get_result();
$stmt->close();

closeDBConnection($conn);

$page_title = 'My Bookings';
include '../includes/header.php';
?>

<div class="container">
    <div class="d-flex justify-content-between align-items-center mb-4">
        <h2><i class="fas fa-book"></i> My Bookings</h2>
        <a href="<?php echo SITE_URL; ?>/user/create_booking.php" class="btn btn-primary">
            <i class="fas fa-plus"></i> New Booking
        </a>
    </div>

    <!-- Filter Tabs -->
    <ul class="nav nav-tabs mb-4">
        <li class="nav-item">
            <a class="nav-link <?php echo $filter === 'all' ? 'active' : ''; ?>" href="?filter=all">All</a>
        </li>
        <li class="nav-item">
            <a class="nav-link <?php echo $filter === 'pending' ? 'active' : ''; ?>" href="?filter=pending">Pending</a>
        </li>
        <li class="nav-item">
            <a class="nav-link <?php echo $filter === 'approved' ? 'active' : ''; ?>" href="?filter=approved">Approved</a>
        </li>
        <li class="nav-item">
            <a class="nav-link <?php echo $filter === 'rejected' ? 'active' : ''; ?>" href="?filter=rejected">Rejected</a>
        </li>
        <li class="nav-item">
            <a class="nav-link <?php echo $filter === 'cancelled' ? 'active' : ''; ?>" href="?filter=cancelled">Cancelled</a>
        </li>
    </ul>

    <div class="card">
        <div class="card-body">
            <?php if ($bookings->num_rows > 0): ?>
            <div class="table-responsive">
                <table class="table table-bordered">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Resource</th>
                            <th>Date</th>
                            <th>Time</th>
                            <th>Purpose</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php while ($booking = $bookings->fetch_assoc()): ?>
                        <tr>
                            <td>#<?php echo $booking['booking_id']; ?></td>
                            <td>
                                <strong><?php echo htmlspecialchars($booking['resource_code']); ?></strong><br>
                                <small><?php echo htmlspecialchars($booking['resource_name']); ?></small>
                            </td>
                            <td><?php echo formatDate($booking['booking_date']); ?></td>
                            <td>
                                <?php echo formatTime($booking['start_time']); ?><br>
                                <small>to <?php echo formatTime($booking['end_time']); ?></small>
                            </td>
                            <td><?php echo htmlspecialchars(mb_substr($booking['purpose'], 0, 50)) . '...'; ?></td>
                            <td>
                                <span class="badge <?php echo getBookingStatusBadge($booking['status']); ?>">
                                    <?php echo ucfirst($booking['status']); ?>
                                </span>
                            </td>
                            <td>
                                <button class="btn btn-sm btn-info" data-toggle="modal" data-target="#viewModal<?php echo $booking['booking_id']; ?>">
                                    <i class="fas fa-eye"></i> View
                                </button>
                                <?php if (in_array($booking['status'], ['pending', 'approved'])): ?>
                                <a href="?cancel=<?php echo $booking['booking_id']; ?>" 
                                   class="btn btn-sm btn-danger"
                                   onclick="return confirm('Are you sure you want to cancel this booking?')">
                                    <i class="fas fa-times"></i> Cancel
                                </a>
                                <?php endif; ?>
                            </td>
                        </tr>

                        <!-- View Modal -->
                        <div class="modal fade" id="viewModal<?php echo $booking['booking_id']; ?>">
                            <div class="modal-dialog">
                                <div class="modal-content">
                                    <div class="modal-header">
                                        <h5 class="modal-title">Booking Details #<?php echo $booking['booking_id']; ?></h5>
                                        <button type="button" class="close" data-dismiss="modal">&times;</button>
                                    </div>
                                    <div class="modal-body">
                                        <div class="table-responsive">
                                            <table class="table table-borderless">
                                                <tr><th>Resource:</th><td><?php echo htmlspecialchars($booking['resource_name']); ?></td></tr>
                                                <tr><th>Code:</th><td><?php echo htmlspecialchars($booking['resource_code']); ?></td></tr>
                                                <tr><th>Location:</th><td><?php echo htmlspecialchars($booking['location']); ?></td></tr>
                                                <tr><th>Date:</th><td><?php echo formatDate($booking['booking_date']); ?></td></tr>
                                                <tr><th>Start Time:</th><td><?php echo formatTime($booking['start_time']); ?></td></tr>
                                                <tr><th>End Time:</th><td><?php echo formatTime($booking['end_time']); ?></td></tr>
                                                <tr><th>Attendees:</th><td><?php echo $booking['attendees']; ?> persons</td></tr>
                                                <tr><th>Purpose:</th><td><?php echo htmlspecialchars($booking['purpose']); ?></td></tr>
                                                <tr><th>Status:</th><td><span class="badge <?php echo getBookingStatusBadge($booking['status']); ?>"><?php echo ucfirst($booking['status']); ?></span></td></tr>
                                                <tr><th>Booked On:</th><td><?php echo formatDateTime($booking['created_at']); ?></td></tr>
                                                <?php if (!empty($booking['admin_notes'])): ?>
                                                <tr><th>Admin Notes:</th><td><?php echo htmlspecialchars($booking['admin_notes']); ?></td></tr>
                                                <?php endif; ?>
                                                <?php if ($booking['approved_at']): ?>
                                                <tr><th>Decision Date:</th><td><?php echo formatDateTime($booking['approved_at']); ?></td></tr>
                                                <?php endif; ?>
                                            </table>
                                        </div>
                                    </div>
                                    <div class="modal-footer">
                                        <button type="button" class="btn btn-secondary" data-dismiss="modal">Close</button>
                                    </div>
                                </div>
                            </div>
                        </div>
                        <?php endwhile; ?>
                    </tbody>
                </table>
            </div>
            <?php else: ?>
            <div class="empty-state">
                <i class="fas fa-calendar-times"></i>
                <h4>No Bookings Found</h4>
                <p>You haven't made any bookings yet.</p>
                <a href="<?php echo SITE_URL; ?>/user/create_booking.php" class="btn btn-primary">
                    <i class="fas fa-plus"></i> Create Your First Booking
                </a>
            </div>
            <?php endif; ?>
        </div>
    </div>
</div>

<?php include '../includes/footer.php'; ?>
