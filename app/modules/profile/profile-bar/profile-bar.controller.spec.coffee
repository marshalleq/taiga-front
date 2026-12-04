###
# This source code is licensed under the terms of the
# GNU Affero General Public License found in the LICENSE file in
# the root directory of this source tree.
#
# Copyright (c) 2021-present Kaleidos INC
###

describe "ProfileBar", ->
    $controller = null
    provide = null
    $rootScope = null
    mocks = {}

    _mockUserService = () ->
        mocks.userService = {
            getStats:  sinon.stub()
        }

        provide.value "tgUserService", mocks.userService


    _mocks = () ->
        module ($provide) ->
            provide = $provide
            _mockUserService()

            return null

    _inject = (callback) ->
        inject (_$controller_, _$rootScope_) ->
            $rootScope = _$rootScope_
            $controller = _$controller_

    beforeEach ->
        module "taigaProfile"
        _mocks()
        _inject()

    it "user stats filled", (done) ->
        userId = 2
        stats = Immutable.fromJS([
            {id: 1},
            {id: 2},
            {id: 3}
        ])

        mocks.userService.getStats.withArgs(userId).promise().resolve(stats)

        $scope = $rootScope.$new

        ctrl = $controller("ProfileBar", $scope, {
            user: Immutable.fromJS(id: userId)
        })
        ctrl.$onInit()

        setTimeout ( ->
            expect(ctrl.stats.toJS()).to.be.eql(stats.toJS())
            done()
        )

    it "does not read bound properties before $onInit runs", () ->
        # Angular only assigns bindToController bindings (like "user") after
        # the constructor returns, so the constructor itself must not touch
        # them - this is how the directive is actually linked in the app,
        # unlike passing "user" as a $controller local above.
        $scope = $rootScope.$new

        expect( () ->
            $controller("ProfileBar", $scope, {})
        ).to.not.throw()
