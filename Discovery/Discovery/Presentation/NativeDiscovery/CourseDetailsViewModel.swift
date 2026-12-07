//
//  ProfileViewModel.swift
//  Profile
//
//  Created by  Stepanok Ivan on 22.09.2022.
//

import Foundation
import Core
import SwiftUI

public enum CourseState {
    case enrollOpen
    /// The enrollment start date is still in the future.
    case enrollNotStarted
    /// The enrollment end date has passed.
    case enrollClose
    case alreadyEnrolled
    /// Invite-only course that the current user is not allowed to enroll in.
    case invitationOnly
    /// Invite-only course that has reached its enrollment limit.
    case courseFull
}

extension CourseDetails {
    /// Enrollment state from the dates alone, using the server's rule: open only
    /// after the start and before the end. Each date is checked on its own, as
    /// either may be missing (and an end before the start must not crash).
    func enrollmentDateState(now: Date = Date()) -> CourseState {
        if let start = enrollmentStart, now <= start {
            return .enrollNotStarted
        }
        if let end = enrollmentEnd, now >= end {
            return .enrollClose
        }
        return .enrollOpen
    }
}

@MainActor
public final class CourseDetailsViewModel: ObservableObject {
    
    @Published var courseDetails: CourseDetails?
    @Published private(set) var isShowProgress = false
    @Published var showError: Bool = false
    @Published var isHorisontal: Bool = false
    /// Server answer to "can this user enroll?" for invite-only courses.
    /// `nil` until known; while `isCheckingEnrollAccess` is true the enroll area shows a spinner.
    @Published private(set) var enrollAccess: EnrollAccess?
    @Published private(set) var isCheckingEnrollAccess = false
    /// Numbers each access check so that only the newest one updates the screen
    /// (the page can reload while an earlier check is still running).
    private var enrollAccessCheckID = 0
    @Published private(set) var isLoadingInviteInstructions = false
    @Published var inviteInstructions: InviteInstructions?
    var errorMessage: String? {
        didSet {
            withAnimation {
                showError = errorMessage != nil
            }
        }
    }
    
    private let interactor: DiscoveryInteractorProtocol
    private let analytics: DiscoveryAnalytics
    let router: DiscoveryRouter
    let config: ConfigProtocol
    let cssInjector: CSSInjector
    let connectivity: ConnectivityProtocol
    let storage: CoreStorage
    
    var userloggedIn: Bool {
        return !(storage.user?.username?.isEmpty ?? true)
    }
    
    public init(
        interactor: DiscoveryInteractorProtocol,
        router: DiscoveryRouter,
        analytics: DiscoveryAnalytics,
        config: ConfigProtocol,
        cssInjector: CSSInjector,
        connectivity: ConnectivityProtocol,
        storage: CoreStorage
    ) {
        self.interactor = interactor
        self.router = router
        self.analytics = analytics
        self.config = config
        self.cssInjector = cssInjector
        self.connectivity = connectivity
        self.storage = storage
    }
    
    @MainActor
    func getCourseDetail(courseID: String, withProgress: Bool = true) async {
        isShowProgress = withProgress
        do {
            if connectivity.isInternetAvaliable {
                courseDetails = try await interactor.getCourseDetails(courseID: courseID)
                if let isEnrolled = courseDetails?.isEnrolled {
                    self.courseDetails?.isEnrolled = isEnrolled
                }
                
                isShowProgress = false
                await checkEnrollAccessIfNeeded()
            } else {
                courseDetails = try await interactor.getLoadedCourseDetails(courseID: courseID)
                if let isEnrolled = courseDetails?.isEnrolled {
                    self.courseDetails?.isEnrolled = isEnrolled
                }
                isShowProgress = false
            }
        } catch let error {
            isShowProgress = false
            if error.isInternetError || error is NoCachedDataError {
                errorMessage = CoreLocalization.Error.slowOrNoInternetConnection
            } else {
                errorMessage = CoreLocalization.Error.unknownError
            }
        }
    }
    
    func courseState(now: Date = Date()) -> CourseState {
        guard let details = courseDetails, !details.isEnrolled else {
            return .alreadyEnrolled
        }
        if details.invitationOnly, let enrollAccess {
            // The server already applied its rules for this user. Invited users and
            // staff may enroll even outside the enrollment dates, so trust its answer.
            // A full course blocks everyone, invited or not, so say that instead.
            if enrollAccess.isCourseFull { return .courseFull }
            return enrollAccess.canEnroll ? .enrollOpen : .invitationOnly
        }
        return details.enrollmentDateState(now: now)
    }

    /// "Enrollment in this course opens on 15 January 2027." in the app's language.
    var enrollmentOpensOnText: String? {
        guard let start = courseDetails?.enrollmentStart else { return nil }
        let formatter = DateFormatter()
        formatter.locale = LanguageManager.appLocale
        formatter.dateStyle = .long
        formatter.timeStyle = .none
        return DiscoveryLocalization.Details.enrollmentOpensOn(formatter.string(from: start))
    }
    
    func showCourseVideo() {
        guard let youtubeURL = URL(string: courseDetails?.courseVideoURL ?? "") else { return }
        let httpsURL = youtubeURL.absoluteString.replacingOccurrences(of: "http://", with: "https://")
        guard let url = URL(string: httpsURL) else { return }
        UIApplication.shared.open(url)
    }
    
    func viewCourseClicked(courseId: String, courseName: String) {
        analytics.viewCourseClicked(courseId: courseId, courseName: courseName)
    }
    
    @MainActor
    func enrollToCourse(id: String) async {
        do {
            analytics.courseEnrollClicked(courseId: id, courseName: courseDetails?.courseTitle ?? "")
            _ = try await interactor.enrollToCourse(courseID: id)
            analytics.courseEnrollSuccess(courseId: id, courseName: courseDetails?.courseTitle ?? "")
            courseDetails?.isEnrolled = true
            NotificationCenter.default.post(name: .onCourseEnrolled, object: id)
        } catch let error {
            if error.isInternetError || error is NoCachedDataError {
                errorMessage = CoreLocalization.Error.slowOrNoInternetConnection
            } else if courseDetails?.invitationOnly == true, enrollAccess?.canEnroll != true {
                // Only blame the invitation when the server didn't confirm this user may enroll.
                errorMessage = DiscoveryLocalization.Details.InviteOnly.enrollError
            } else {
                errorMessage = CoreLocalization.Error.unknownError
            }
        }
    }
    
    /// For invite-only courses, asks the server whether this user may enroll
    /// (staff and invited users can). Any failure leaves the Enroll button in place.
    func checkEnrollAccessIfNeeded() async {
        enrollAccessCheckID += 1
        let checkID = enrollAccessCheckID
        guard let details = courseDetails,
              details.invitationOnly,
              !details.isEnrolled,
              userloggedIn else {
            enrollAccess = nil
            isCheckingEnrollAccess = false
            return
        }
        isCheckingEnrollAccess = true
        let access = try? await interactor.getEnrollAccess(courseID: details.courseID)
        // A newer check started while this one was waiting: let that one decide.
        guard checkID == enrollAccessCheckID else { return }
        enrollAccess = access
        isCheckingEnrollAccess = false
    }
    
    /// Loads the partner's "how to get an invite" text and opens the popup.
    /// Falls back to a default message if the partner set none or the server fails.
    /// Without a connection it shows the usual no-internet message instead, so the
    /// learner knows real instructions may exist.
    func showInviteInstructions() async {
        guard let courseID = courseDetails?.courseID, !isLoadingInviteInstructions else { return }
        guard connectivity.isInternetAvaliable else {
            errorMessage = CoreLocalization.Error.slowOrNoInternetConnection
            return
        }
        isLoadingInviteInstructions = true
        defer { isLoadingInviteInstructions = false }
        var html: String?
        do {
            html = try await interactor.getInviteInstructions(courseID: courseID)
        } catch {
            if error.isInternetError {
                errorMessage = CoreLocalization.Error.slowOrNoInternetConnection
                return
            }
        }
        // Parse the HTML once here, not in the view: the HTML reader is slow and
        // must not run again every time SwiftUI redraws the popup.
        let message = html.flatMap(InviteInstructionsView.attributedText(fromHTML:))
        withAnimation(.easeInOut(duration: 0.25)) {
            inviteInstructions = InviteInstructions(message: message)
        }
    }
    
    func hideInviteInstructions() {
        withAnimation(.easeInOut(duration: 0.25)) {
            inviteInstructions = nil
        }
    }
}

/// Content of the "How to get an invite" popup, already turned into text with tappable links.
/// `message` is nil when the partner set no instructions (the popup then shows a default text).
struct InviteInstructions: Equatable {
    let message: AttributedString?
}
