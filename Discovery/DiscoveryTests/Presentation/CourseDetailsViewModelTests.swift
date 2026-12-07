//
//  CourseDetailsViewModelTests.swift
//  CourseDetailsTests
//
//  Created by  Stepanok Ivan on 20.01.2023.
//

import SwiftyMocky
import XCTest
@testable import Core
@testable import Discovery
import Alamofire
import SwiftUI

@MainActor
final class CourseDetailsViewModelTests: XCTestCase {

    func testGetCourseDetailSuccess() async throws {
        let interactor = DiscoveryInteractorProtocolMock()
        let router = DiscoveryRouterMock()
        let analytics = DiscoveryAnalyticsMock()
        let config = ConfigMock()
        let cssInjector = CSSInjectorMock()
        let connectivity = ConnectivityProtocolMock()
        
        Given(connectivity, .isInternetAvaliable(getter: true))
        
        let viewModel = CourseDetailsViewModel(interactor: interactor,
                                               router: router,
                                               analytics: analytics,
                                               config: config,
                                               cssInjector: cssInjector,
                                               connectivity: connectivity,
                                               storage: CoreStorageMock())
        
        let courseDetails = CourseDetails(
            courseID: "123",
            org: "org",
            courseTitle: "title",
            courseDescription: "description",
            longDescription: nil,
            courseRequirement: nil,
            learningOutcomes: nil,
            instructors: nil,
            courseStart: Date(),
            courseEnd: nil,
            enrollmentStart: nil,
            enrollmentEnd: nil,
            isEnrolled: true,
            overviewHTML: "",
            courseBannerURL: "",
            courseVideoURL: nil,
            courseRawImage: nil
        )
        
        
        Given(interactor, .getCourseDetails(courseID: "123",
                                            willReturn: courseDetails))
        
        await viewModel.getCourseDetail(courseID: "123")
        
        Verify(interactor, 1, .getCourseDetails(courseID: .any))
        
        XCTAssertFalse(viewModel.isShowProgress)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.showError)
    }
    
    func testGetCourseDetailSuccessOffline() async throws {
        let interactor = DiscoveryInteractorProtocolMock()
        let router = DiscoveryRouterMock()
        let analytics = DiscoveryAnalyticsMock()
        let config = ConfigMock()
        let cssInjector = CSSInjectorMock()
        let connectivity = ConnectivityProtocolMock()
        
        Given(connectivity, .isInternetAvaliable(getter: false))
        
        let viewModel = CourseDetailsViewModel(interactor: interactor,
                                               router: router,
                                               analytics: analytics,
                                               config: config,
                                               cssInjector: cssInjector,
                                               connectivity: connectivity,
                                               storage: CoreStorageMock())
        
        let courseDetails = CourseDetails(
            courseID: "123",
            org: "org",
            courseTitle: "title",
            courseDescription: "description",
            longDescription: nil,
            courseRequirement: nil,
            learningOutcomes: nil,
            instructors: nil,
            courseStart: Date(),
            courseEnd: nil,
            enrollmentStart: nil,
            enrollmentEnd: nil,
            isEnrolled: true,
            overviewHTML: "",
            courseBannerURL: "",
            courseVideoURL: nil,
            courseRawImage: nil
        )
        
        Given(interactor, .getLoadedCourseDetails(courseID: "123",
                                                   willReturn: courseDetails))
        
        await viewModel.getCourseDetail(courseID: "123")
        
        Verify(interactor, 1, .getLoadedCourseDetails(courseID: .any))
        
        XCTAssertFalse(viewModel.isShowProgress)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.showError)
    }
    
    func testGetCourseDetailNoInternetError() async throws {
        let interactor = DiscoveryInteractorProtocolMock()
        let router = DiscoveryRouterMock()
        let analytics = DiscoveryAnalyticsMock()
        let config = ConfigMock()
        let cssInjector = CSSInjectorMock()
        let connectivity = ConnectivityProtocolMock()
        
        Given(connectivity, .isInternetAvaliable(getter: true))
        
        let viewModel = CourseDetailsViewModel(interactor: interactor,
                                               router: router,
                                               analytics: analytics,
                                               config: config,
                                               cssInjector: cssInjector,
                                               connectivity: connectivity,
                                               storage: CoreStorageMock())
        
        let noInternetError = AFError.sessionInvalidated(error: URLError(.notConnectedToInternet))

        Given(interactor, .getCourseDetails(courseID: "123",
                                            willThrow: noInternetError))
        
        await viewModel.getCourseDetail(courseID: "123")
        
        Verify(interactor, 1, .getCourseDetails(courseID: .any))
        
        XCTAssertFalse(viewModel.isShowProgress)
        XCTAssertEqual(viewModel.errorMessage, CoreLocalization.Error.slowOrNoInternetConnection)
        XCTAssertTrue(viewModel.showError)
    }
    
    func testGetCourseDetailNoCacheError() async throws {
        let interactor = DiscoveryInteractorProtocolMock()
        let router = DiscoveryRouterMock()
        let analytics = DiscoveryAnalyticsMock()
        let config = ConfigMock()
        let cssInjector = CSSInjectorMock()
        let connectivity = ConnectivityProtocolMock()
        
        Given(connectivity, .isInternetAvaliable(getter: true))
        
        let viewModel = CourseDetailsViewModel(interactor: interactor,
                                               router: router,
                                               analytics: analytics,
                                               config: config,
                                               cssInjector: cssInjector,
                                               connectivity: connectivity,
                                               storage: CoreStorageMock())
        
        Given(interactor, .getCourseDetails(courseID: "123",
                                            willThrow: NoCachedDataError()))
        
        await viewModel.getCourseDetail(courseID: "123")
        
        Verify(interactor, 1, .getCourseDetails(courseID: .any))
        
        XCTAssertFalse(viewModel.isShowProgress)
        XCTAssertEqual(viewModel.errorMessage, CoreLocalization.Error.slowOrNoInternetConnection)
        XCTAssertTrue(viewModel.showError)
    }
    
    func testGetCourseDetailUnknownError() async throws {
        let interactor = DiscoveryInteractorProtocolMock()
        let router = DiscoveryRouterMock()
        let analytics = DiscoveryAnalyticsMock()
        let config = ConfigMock()
        let cssInjector = CSSInjectorMock()
        let connectivity = ConnectivityProtocolMock()
        
        Given(connectivity, .isInternetAvaliable(getter: true))
        
        let viewModel = CourseDetailsViewModel(interactor: interactor,
                                               router: router,
                                               analytics: analytics,
                                               config: config,
                                               cssInjector: cssInjector,
                                               connectivity: connectivity,
                                               storage: CoreStorageMock())
        
        Given(interactor, .getCourseDetails(courseID: "123",
                                            willThrow: NSError(domain: "error", code: -1, userInfo: nil)))
        
        await viewModel.getCourseDetail(courseID: "123")
        
        Verify(interactor, 1, .getCourseDetails(courseID: .any))
        
        XCTAssertFalse(viewModel.isShowProgress)
        XCTAssertEqual(viewModel.errorMessage, CoreLocalization.Error.unknownError)
        XCTAssertTrue(viewModel.showError)
    }
    
    func testEnrollToCourseSuccess() async throws {
        let interactor = DiscoveryInteractorProtocolMock()
        let router = DiscoveryRouterMock()
        let analytics = DiscoveryAnalyticsMock()
        let config = ConfigMock()
        let cssInjector = CSSInjectorMock()
        let connectivity = ConnectivityProtocolMock()
        
        Given(connectivity, .isInternetAvaliable(getter: true))
        
        let viewModel = CourseDetailsViewModel(interactor: interactor,
                                               router: router,
                                               analytics: analytics,
                                               config: config,
                                               cssInjector: cssInjector,
                                               connectivity: connectivity,
                                               storage: CoreStorageMock())
        
        Given(interactor, .enrollToCourse(courseID: "123", willReturn: true))
        
        await viewModel.enrollToCourse(id: "123")
        
        Verify(interactor, 1, .enrollToCourse(courseID: .any))
        Verify(analytics, .courseEnrollClicked(courseId: .any, courseName: .any))
        Verify(analytics, .courseEnrollSuccess(courseId: .any, courseName: .any))
        
        XCTAssertFalse(viewModel.isShowProgress)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.showError)
    }
    
    func testEnrollToCourseUnknownError() async throws {
        let interactor = DiscoveryInteractorProtocolMock()
        let router = DiscoveryRouterMock()
        let analytics = DiscoveryAnalyticsMock()
        let config = ConfigMock()
        let cssInjector = CSSInjectorMock()
        let connectivity = ConnectivityProtocolMock()
        
        Given(connectivity, .isInternetAvaliable(getter: true))
        
        let viewModel = CourseDetailsViewModel(interactor: interactor,
                                               router: router,
                                               analytics: analytics,
                                               config: config,
                                               cssInjector: cssInjector,
                                               connectivity: connectivity,
                                               storage: CoreStorageMock())
        
        Given(interactor, .enrollToCourse(courseID: "123",
                                          willThrow: AFError.explicitlyCancelled))
        
        await viewModel.enrollToCourse(id: "123")
        
        Verify(interactor, 1, .enrollToCourse(courseID: .any))
        Verify(analytics, .courseEnrollClicked(courseId: .any, courseName: .any))
        
        XCTAssertFalse(viewModel.isShowProgress)
        XCTAssertEqual(viewModel.errorMessage, CoreLocalization.Error.unknownError)
        XCTAssertTrue(viewModel.showError)
    }
    
    func testEnrollToCourseNoInternetError() async throws {
        let interactor = DiscoveryInteractorProtocolMock()
        let router = DiscoveryRouterMock()
        let analytics = DiscoveryAnalyticsMock()
        let config = ConfigMock()
        let cssInjector = CSSInjectorMock()
        let connectivity = ConnectivityProtocolMock()
        
        Given(connectivity, .isInternetAvaliable(getter: true))
        
        let viewModel = CourseDetailsViewModel(interactor: interactor,
                                               router: router,
                                               analytics: analytics,
                                               config: config,
                                               cssInjector: cssInjector,
                                               connectivity: connectivity,
                                               storage: CoreStorageMock())
        
        let noInternetError = AFError.sessionInvalidated(error: URLError(.notConnectedToInternet))

        Given(interactor, .enrollToCourse(courseID: "123",
                                          willThrow: noInternetError))
        
        await viewModel.enrollToCourse(id: "123")
        
        Verify(interactor, 1, .enrollToCourse(courseID: .any))
        
        XCTAssertFalse(viewModel.isShowProgress)
        XCTAssertEqual(viewModel.errorMessage, CoreLocalization.Error.slowOrNoInternetConnection)
        XCTAssertTrue(viewModel.showError)
    }
    
    func testEnrollToCourseNoCacheError() async throws {
        let interactor = DiscoveryInteractorProtocolMock()
        let router = DiscoveryRouterMock()
        let analytics = DiscoveryAnalyticsMock()
        let config = ConfigMock()
        let cssInjector = CSSInjectorMock()
        let connectivity = ConnectivityProtocolMock()
        
        Given(connectivity, .isInternetAvaliable(getter: true))
        
        let viewModel = CourseDetailsViewModel(interactor: interactor,
                                               router: router,
                                               analytics: analytics,
                                               config: config,
                                               cssInjector: cssInjector,
                                               connectivity: connectivity,
                                               storage: CoreStorageMock())
        
        Given(interactor, .enrollToCourse(courseID: "123",
                                          willThrow: NoCachedDataError()))
        
        await viewModel.enrollToCourse(id: "123")
        
        Verify(interactor, 1, .enrollToCourse(courseID: .any))
        
        XCTAssertFalse(viewModel.isShowProgress)
        XCTAssertEqual(viewModel.errorMessage, CoreLocalization.Error.slowOrNoInternetConnection)
        XCTAssertTrue(viewModel.showError)
    }
    

    // MARK: - Invite-only courses

    private func makeInviteOnlyViewModel(
        interactor: DiscoveryInteractorProtocolMock,
        loggedIn: Bool = true
    ) -> CourseDetailsViewModel {
        let connectivity = ConnectivityProtocolMock()
        Given(connectivity, .isInternetAvaliable(getter: true))
        let storage = CoreStorageMock()
        Given(storage, .user(getter: loggedIn
            ? DataLayer.User(id: 1, username: "learner", email: nil, name: nil, userAvatar: nil)
            : nil))
        return CourseDetailsViewModel(interactor: interactor,
                                      router: DiscoveryRouterMock(),
                                      analytics: DiscoveryAnalyticsMock(),
                                      config: ConfigMock(),
                                      cssInjector: CSSInjectorMock(),
                                      connectivity: connectivity,
                                      storage: storage)
    }

    private func makeCourseDetails(
        invitationOnly: Bool,
        isEnrolled: Bool = false,
        enrollmentStart: Date? = nil,
        enrollmentEnd: Date? = nil
    ) -> CourseDetails {
        CourseDetails(
            courseID: "123",
            org: "org",
            courseTitle: "title",
            courseDescription: nil,
            longDescription: nil,
            courseRequirement: nil,
            learningOutcomes: nil,
            instructors: nil,
            courseStart: nil,
            courseEnd: nil,
            enrollmentStart: enrollmentStart,
            enrollmentEnd: enrollmentEnd,
            isEnrolled: isEnrolled,
            overviewHTML: "",
            courseBannerURL: "",
            courseVideoURL: nil,
            courseRawImage: nil,
            invitationOnly: invitationOnly
        )
    }

    func testInviteOnlyCourseUserCannotEnrollShowsInvitationOnly() async {
        let interactor = DiscoveryInteractorProtocolMock()
        let viewModel = makeInviteOnlyViewModel(interactor: interactor)
        Given(interactor, .getCourseDetails(courseID: "123", willReturn: makeCourseDetails(invitationOnly: true)))
        Given(interactor, .getEnrollAccess(courseID: "123", willReturn: EnrollAccess(canEnroll: false, isCourseFull: false)))

        await viewModel.getCourseDetail(courseID: "123")

        Verify(interactor, 1, .getEnrollAccess(courseID: .any))
        XCTAssertEqual(viewModel.courseState(), .invitationOnly)
        XCTAssertFalse(viewModel.isCheckingEnrollAccess)
    }

    func testInviteOnlyCourseInvitedUserCanEnrollShowsEnroll() async {
        let interactor = DiscoveryInteractorProtocolMock()
        let viewModel = makeInviteOnlyViewModel(interactor: interactor)
        Given(interactor, .getCourseDetails(courseID: "123", willReturn: makeCourseDetails(invitationOnly: true)))
        Given(interactor, .getEnrollAccess(courseID: "123", willReturn: EnrollAccess(canEnroll: true, isCourseFull: false)))

        await viewModel.getCourseDetail(courseID: "123")

        XCTAssertEqual(viewModel.courseState(), .enrollOpen)
    }

    func testInviteOnlyCourseAccessCheckFailsKeepsEnroll() async {
        let interactor = DiscoveryInteractorProtocolMock()
        let viewModel = makeInviteOnlyViewModel(interactor: interactor)
        Given(interactor, .getCourseDetails(courseID: "123", willReturn: makeCourseDetails(invitationOnly: true)))
        Given(interactor, .getEnrollAccess(courseID: "123", willThrow: NSError(domain: "test", code: 500)))

        await viewModel.getCourseDetail(courseID: "123")

        XCTAssertEqual(viewModel.courseState(), .enrollOpen)
        XCTAssertNil(viewModel.errorMessage)
    }

    func testRegularCourseSkipsAccessCheck() async {
        let interactor = DiscoveryInteractorProtocolMock()
        let viewModel = makeInviteOnlyViewModel(interactor: interactor)
        Given(interactor, .getCourseDetails(courseID: "123", willReturn: makeCourseDetails(invitationOnly: false)))

        await viewModel.getCourseDetail(courseID: "123")

        Verify(interactor, 0, .getEnrollAccess(courseID: .any))
        XCTAssertEqual(viewModel.courseState(), .enrollOpen)
    }

    func testInviteOnlyCourseLoggedOutSkipsAccessCheck() async {
        let interactor = DiscoveryInteractorProtocolMock()
        let viewModel = makeInviteOnlyViewModel(interactor: interactor, loggedIn: false)
        Given(interactor, .getCourseDetails(courseID: "123", willReturn: makeCourseDetails(invitationOnly: true)))

        await viewModel.getCourseDetail(courseID: "123")

        Verify(interactor, 0, .getEnrollAccess(courseID: .any))
        XCTAssertEqual(viewModel.courseState(), .enrollOpen)
    }

    func testEnrollToInviteOnlyCourseErrorShowsInviteMessage() async {
        let interactor = DiscoveryInteractorProtocolMock()
        let viewModel = makeInviteOnlyViewModel(interactor: interactor)
        viewModel.courseDetails = makeCourseDetails(invitationOnly: true)
        Given(interactor, .enrollToCourse(courseID: "123", willThrow: NSError(domain: "test", code: 400)))

        await viewModel.enrollToCourse(id: "123")

        XCTAssertEqual(viewModel.errorMessage, DiscoveryLocalization.Details.InviteOnly.enrollError)
    }

    func testEnrollErrorForInvitedUserShowsGenericMessage() async {
        let (viewModel, interactor) = await loadedViewModel(makeCourseDetails(invitationOnly: true), canEnroll: true)
        Given(interactor, .enrollToCourse(courseID: "123", willThrow: NSError(domain: "test", code: 500)))

        await viewModel.enrollToCourse(id: "123")

        XCTAssertEqual(viewModel.errorMessage, CoreLocalization.Error.unknownError)
    }

    func testInviteOnlyFullCourseShowsCourseFull() async {
        let interactor = DiscoveryInteractorProtocolMock()
        let viewModel = makeInviteOnlyViewModel(interactor: interactor)
        Given(interactor, .getCourseDetails(courseID: "123", willReturn: makeCourseDetails(invitationOnly: true)))
        Given(interactor, .getEnrollAccess(courseID: "123", willReturn: EnrollAccess(canEnroll: true, isCourseFull: true)))

        await viewModel.getCourseDetail(courseID: "123")

        XCTAssertEqual(viewModel.courseState(), .courseFull)
    }

    func testShowInviteInstructionsUsesServerText() async {
        let interactor = DiscoveryInteractorProtocolMock()
        let viewModel = makeInviteOnlyViewModel(interactor: interactor)
        viewModel.courseDetails = makeCourseDetails(invitationOnly: true)
        Given(interactor, .getInviteInstructions(courseID: "123", willReturn: "<p>Ask us</p>"))

        await viewModel.showInviteInstructions()

        XCTAssertNotNil(viewModel.inviteInstructions)
        XCTAssertEqual(viewModel.inviteInstructions?.message.map { String($0.characters) }, "Ask us")
    }

    func testShowInviteInstructionsFallsBackToDefault() async {
        let interactor = DiscoveryInteractorProtocolMock()
        let viewModel = makeInviteOnlyViewModel(interactor: interactor)
        viewModel.courseDetails = makeCourseDetails(invitationOnly: true)
        Given(interactor, .getInviteInstructions(courseID: "123", willThrow: NSError(domain: "test", code: 404)))

        await viewModel.showInviteInstructions()

        XCTAssertNotNil(viewModel.inviteInstructions)
        XCTAssertNil(viewModel.inviteInstructions?.message)
    }

    func testInviteInstructionsHTMLKeepsOnlyWebLinks() {
        let html = "<p>See <a href=\"https://palpung.org\">palpung.org</a> or "
            + "<a href=\"javascript:alert(1)\">this</a>.</p>"
        let text = InviteInstructionsView.attributedText(fromHTML: html)

        XCTAssertEqual(text.map { String($0.characters) }, "See palpung.org or this.")
        let links = text?.runs.compactMap { $0.link } ?? []
        // The HTML reader normalises "https://palpung.org" to end with a slash.
        XCTAssertEqual(links.map { $0.absoluteString }, ["https://palpung.org/"])
    }

    func testInviteInstructionsShortensBareLinks() {
        let html = "<p>See <a href=\"https://www.palpung.org/english/\">https://www.palpung.org/english/</a> "
            + "or <a href=\"https://palpung.org\">our site</a>.</p>"
        let text = InviteInstructionsView.attributedText(fromHTML: html)

        XCTAssertEqual(text.map { String($0.characters) }, "See palpung.org/english or our site.")
        let links = text?.runs.compactMap { $0.link } ?? []
        XCTAssertEqual(links.map { $0.absoluteString }, ["https://www.palpung.org/english/", "https://palpung.org/"])
    }

    // MARK: - Enrollment dates

    private let day: TimeInterval = 24 * 60 * 60

    private func loadedViewModel(_ details: CourseDetails, canEnroll: Bool? = nil) async -> (CourseDetailsViewModel, DiscoveryInteractorProtocolMock) {
        let interactor = DiscoveryInteractorProtocolMock()
        let viewModel = makeInviteOnlyViewModel(interactor: interactor)
        Given(interactor, .getCourseDetails(courseID: "123", willReturn: details))
        if let canEnroll {
            Given(interactor, .getEnrollAccess(courseID: "123", willReturn: EnrollAccess(canEnroll: canEnroll, isCourseFull: false)))
        }
        await viewModel.getCourseDetail(courseID: "123")
        return (viewModel, interactor)
    }

    func testEnrollmentNotStartedWithStartAndEnd() async {
        let now = Date()
        let (viewModel, _) = await loadedViewModel(makeCourseDetails(
            invitationOnly: false,
            enrollmentStart: now.addingTimeInterval(10 * day),
            enrollmentEnd: now.addingTimeInterval(40 * day)
        ))
        XCTAssertEqual(viewModel.courseState(now: now), .enrollNotStarted)
        XCTAssertNotNil(viewModel.enrollmentOpensOnText)
    }

    func testEnrollmentNotStartedWithOnlyStart() async {
        let now = Date()
        let (viewModel, _) = await loadedViewModel(makeCourseDetails(
            invitationOnly: false,
            enrollmentStart: now.addingTimeInterval(10 * day)
        ))
        XCTAssertEqual(viewModel.courseState(now: now), .enrollNotStarted)
    }

    func testEnrollmentOpenBetweenDates() async {
        let now = Date()
        let (viewModel, _) = await loadedViewModel(makeCourseDetails(
            invitationOnly: false,
            enrollmentStart: now.addingTimeInterval(-10 * day),
            enrollmentEnd: now.addingTimeInterval(10 * day)
        ))
        XCTAssertEqual(viewModel.courseState(now: now), .enrollOpen)
    }

    func testEnrollmentClosedAfterEnd() async {
        let now = Date()
        let (viewModel, _) = await loadedViewModel(makeCourseDetails(
            invitationOnly: false,
            enrollmentStart: now.addingTimeInterval(-40 * day),
            enrollmentEnd: now.addingTimeInterval(-10 * day)
        ))
        XCTAssertEqual(viewModel.courseState(now: now), .enrollClose)
    }

    func testEnrollmentClosedWithOnlyEnd() async {
        let now = Date()
        let (viewModel, _) = await loadedViewModel(makeCourseDetails(
            invitationOnly: false,
            enrollmentEnd: now.addingTimeInterval(-1 * day)
        ))
        XCTAssertEqual(viewModel.courseState(now: now), .enrollClose)
    }

    func testEndBeforeStartDoesNotCrash() async {
        let now = Date()
        let (viewModel, _) = await loadedViewModel(makeCourseDetails(
            invitationOnly: false,
            enrollmentStart: now.addingTimeInterval(10 * day),
            enrollmentEnd: now.addingTimeInterval(-10 * day)
        ))
        XCTAssertEqual(viewModel.courseState(now: now), .enrollNotStarted)
    }

    func testInviteOnlyNotStartedUninvitedSeesInviteOnly() async {
        let now = Date()
        let (viewModel, _) = await loadedViewModel(makeCourseDetails(
            invitationOnly: true,
            enrollmentStart: now.addingTimeInterval(10 * day)
        ), canEnroll: false)
        XCTAssertEqual(viewModel.courseState(now: now), .invitationOnly)
    }

    func testInviteOnlyInvitedUserCanEnrollOutsideDates() async {
        let now = Date()
        let (viewModel, _) = await loadedViewModel(makeCourseDetails(
            invitationOnly: true,
            enrollmentStart: now.addingTimeInterval(10 * day)
        ), canEnroll: true)
        XCTAssertEqual(viewModel.courseState(now: now), .enrollOpen)
    }
}
